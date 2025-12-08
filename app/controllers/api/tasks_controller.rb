module Api
  class TasksController < ApplicationController
    skip_forgery_protection

    before_action :authorize!
    before_action :set_task, only: [:show, :update, :destroy]

    def index
      project = current_user.projects.find(params[:project_id])
      render json: project.tasks
    end

    def create
      project = current_user.projects.find(params[:project_id])
      task = project.tasks.build(task_params)

      if task.save
        render json: task, status: :created
      else
        render json: { errors: task.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def show
      render json: @task
    end

    def update
      if @task.update(task_params)
        render json: @task
      else
        render json: { errors: @task.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      @task.destroy
      head :no_content
    end

    private

    def set_task
      @task = Task.joins(:project)
                  .where(projects: { user_id: current_user.id })
                  .find(params[:id])
    end

    def task_params
      params.require(:task).permit(:title, :description, :status)
    end
  end
end
