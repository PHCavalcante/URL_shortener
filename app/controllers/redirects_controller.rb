class RedirectsController < ApplicationController
  # público — não exige autenticação
  def show
    begin
      url = Url.find_by(short_code: params[:short_code])

      if url.nil?
        logger.info("[redirects#show] short_code=#{params[:short_code]} não encontrado")
        render plain: "Link inválido", status: :not_found
        return
      end

      if url.expired?
        logger.info("[redirects#show] short_code=#{params[:short_code]} expirado (expires_at=#{url.expires_at})")
        render plain: "Link expirado", status: :not_found
        return
      end

      # garante que original_url está com esquema
      original = url.original_url.to_s.strip
      begin
        parsed = URI.parse(original)
        unless parsed.scheme
          parsed = URI.parse("https://#{original}")
        end
        safe_target = parsed.to_s
      rescue URI::InvalidURIError => e
        logger.error("[redirects#show] short_code=#{params[:short_code]} original_url inválida: #{original} — erro: #{e.message}")
        render plain: "URL de destino inválida", status: :unprocessable_entity
        return
      end

      logger.info("[redirects#show] redirecionando short_code=#{params[:short_code]} -> #{safe_target}")
      url.increment!(:visits)
      # Allow_other_host para Rails >= 7; se estiver em versão antiga, use redirect_to safe_target
      redirect_to safe_target, allow_other_host: true
    rescue => e
      logger.error("[redirects#show] erro inesperado: #{e.class} #{e.message}\n#{e.backtrace.first(10).join("\n")}")
      render plain: "Erro interno", status: :internal_server_error
    end
  end
end
