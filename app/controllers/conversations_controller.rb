class ConversationsController < ApplicationController
  def index
    @conversations = Conversation.involving(current_user)
  end

  def show
    @conversations = Conversation.involving(current_user)
    @conversation = @conversations.find(params[:id])
    @conversation.messages.unread.where.not(user: current_user).update_all(read_at: Time.current)
    @message = Message.new
  end

  def new
    @conversation = Conversation.new
  end

  def create
    other_id = conversation_params[:user_b_id]
    existing = Conversation.involving(current_user).find_by(user_a_id: other_id) || Conversation.involving(current_user).find_by(user_b_id: other_id)
    if existing
      redirect_to conversation_path(existing)
      return
    end
    @conversation = Conversation.new(conversation_params)
    @conversation.user_a = current_user
    if @conversation.save
      redirect_to conversation_path(@conversation),
                  notice: "Votre conversation avec #{@conversation.user_b.name} a bien été créée."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def conversation_params
    params.require(:conversation).permit(:user_b_id)
  end
end
