class ConversationsController < ApplicationController
  def index
    @conversations = my_conversations
  end

  def show
    @conversations = my_conversations
    @conversation = @conversations.find(params[:id])
    @message = Message.new
  end

  def new
    @conversation = Conversation.new
  end

  def create
    other_id = conversation_params[:user_b_id]
    existing = my_conversations.find_by(user_a_id: other_id) || my_conversations.find_by(user_b_id: other_id)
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

  def my_conversations
    Conversation.where(user_a: current_user).or(Conversation.where(user_b: current_user))
  end

  def conversation_params
    params.require(:conversation).permit(:user_b_id)
  end
end
