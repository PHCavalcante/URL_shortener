class Url < ApplicationRecord
  belongs_to :user

  before_validation :generate_short_code, on: :create
  before_validation :normalize_original_url

  validates :original_url, presence: true
  validates :short_code, presence: true, uniqueness: true

  def normalize_original_url
    return if original_url.blank?

    # remove espaços iniciais/finais
    self.original_url = original_url.strip

    begin
      uri = URI.parse(self.original_url)
      # se não tiver esquema, assume https
      unless uri.scheme
        self.original_url = "https://#{self.original_url}"
      end
    rescue URI::InvalidURIError
      # tenta uma última chance forçando https
      self.original_url = "https://#{self.original_url}"
    end
  end

  def expired?
    expires_at.present? && Time.current > expires_at
  end

  private

  def generate_short_code
    return if short_code.present?

    loop do
      candidate = SecureRandom.alphanumeric(6).downcase
      unless Url.exists?(short_code: candidate)
        self.short_code = candidate
        break
      end
    end
  end
end
