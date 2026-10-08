# Be sure to restart your server when you modify this file.

# Handle Cross-Origin Resource Sharing (CORS) para que o app (Expo/React Native)
# consiga chamar a API. Requests do app nativo não enviam cabeçalho Origin, mas
# o CORS é necessário para a versão web do Expo e para ferramentas de dev.
#
# Em desenvolvimento liberamos qualquer origem para simplificar. Em produção,
# defina a env CORS_ORIGINS (lista separada por vírgula) com os domínios permitidos.

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    if Rails.env.development? || Rails.env.test?
      origins "*"
    else
      origins ENV.fetch("CORS_ORIGINS", "").split(",").map(&:strip)
    end

    resource "*",
      headers: :any,
      expose: %w[Authorization],
      methods: %i[get post put patch delete options head]
  end
end
