class ContactMailer < ApplicationMailer
  def new_message(user, message)
    @user = user
    @message = message

    mail(
      to: ENV.fetch("CONTACT_EMAIL"),
      reply_to: @user.email,
      subject: "[Glane] Nouveau message de #{@user.name}"
    )
  end
end
