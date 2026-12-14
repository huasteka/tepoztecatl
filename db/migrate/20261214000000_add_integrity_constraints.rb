class AddIntegrityConstraints < ActiveRecord::Migration[8.1]
  UNIQUE = {
    storages: %i[code],
    measure_units: %i[acronym],
    items: %i[code],
    stocks: %i[storage_id item_id]
  }.freeze

  REQUIRED = {
    storages: %i[code name],
    measure_units: %i[name acronym],
    items: %i[code],
    stocks: %i[quantity],
    operations: %i[operation_type quantity stock_id]
  }.freeze

  # Unbounded numerics that now match stocks.quantity
  SCALED = {
    items: %i[input_quantity output_quantity],
    operations: %i[quantity]
  }.freeze

  def up
    refuse_to_touch_bad_rows

    UNIQUE.each { |table, columns| add_index table, columns, unique: true }
    each_column(REQUIRED) { |table, column| change_column_null table, column, false }
    each_column(SCALED) { |table, column| change_column table, column, :decimal, precision: 12, scale: 2 }
  end

  def down
    each_column(SCALED) { |table, column| change_column table, column, :decimal }
    each_column(REQUIRED) { |table, column| change_column_null table, column, true }
    UNIQUE.each { |table, columns| remove_index table, column: columns }
  end

  private

  def each_column(tables)
    tables.each { |table, columns| columns.each { |column| yield table, column } }
  end

  # Existing data is never deleted or rounded here: list what must be fixed by hand
  def refuse_to_touch_bad_rows
    problems = duplicates + missing_values + lossy_values
    return if problems.empty?

    raise "Fix these rows before migrating:\n#{problems.join("\n")}"
  end

  def duplicates
    UNIQUE.flat_map do |table, columns|
      list = columns.join(", ")
      present = columns.map { |column| "#{column} IS NOT NULL" }.join(" AND ")
      select_values(<<~SQL).map { |ids| "#{table}: duplicate #{list} in ids #{ids}" }
        SELECT string_agg(id::text, ', ' ORDER BY id) FROM #{table}
        WHERE #{present} GROUP BY #{list} HAVING count(*) > 1
      SQL
    end
  end

  def missing_values
    REQUIRED.flat_map do |table, columns|
      columns.filter_map { |column| offenders(table, "#{column} IS NULL", "#{column} is empty") }
    end
  end

  def lossy_values
    SCALED.flat_map do |table, columns|
      columns.filter_map do |column|
        offenders(table, "#{column} <> round(#{column}, 2) OR abs(#{column}) >= 10000000000",
                  "#{column} does not fit numeric(12, 2)")
      end
    end
  end

  def offenders(table, condition, problem)
    ids = select_values("SELECT id FROM #{table} WHERE #{condition} ORDER BY id")
    "#{table}: #{problem} in ids #{ids.join(', ')}" if ids.any?
  end
end
