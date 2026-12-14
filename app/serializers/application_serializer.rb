class ApplicationSerializer < ActiveModel::Serializer
  private

  # A nested object inside attributes: the record's id plus the named fields
  def summary(record, *fields)
    record.slice(:id, *fields)
  end
end
