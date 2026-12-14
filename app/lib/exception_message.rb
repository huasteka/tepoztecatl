class ExceptionMessage
  def self.missing_token
    I18n.t(:missing_token, scope: [ :exception, :messages ])
  end
end
