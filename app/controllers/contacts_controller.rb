class ContactsController < ApplicationController
  def new
  end

  def create
    message = contact_params[:message]

    if message.blank?
      flash.now[:alert] = "Écrivez un message avant d'envoyer."
      render :new, status: :unprocessable_entity
    else
      ContactMailer.new_message(current_user, message).deliver_now
      redirect_to posts_path, notice: "Votre message a bien été envoyé", status: :see_other
    end
  end

  private

  def contact_params
    params.require(:contact).permit(:message)
  end
end
