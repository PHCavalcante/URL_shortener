class UrlsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_url, only: [:edit, :update, :destroy, :stats]

  def index
    @urls = current_user.urls.order(created_at: :desc)
  end

  def new
    @url = current_user.urls.new
  end

  def create
    @url = current_user.urls.new(url_params)
    if @url.save
      redirect_to urls_path, notice: "URL encurtada: #{full_short_url(@url)}"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @url.update(url_params)
      redirect_to urls_path, notice: "Atualizado."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @url.destroy
    redirect_to urls_path, notice: "Removido."
  end

  def stats
    # exibe estatísticas básicas
  end

  private

  def set_url
    @url = current_user.urls.find(params[:id])
  end

  def url_params
    params.require(:url).permit(:original_url, :title, :expires_at)
  end

  def full_short_url(url)
    "#{request.base_url}/#{url.short_code}"
  end
end
