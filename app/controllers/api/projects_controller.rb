module Api
  class ProjectsController < ApplicationController
    skip_forgery_protection
    
    before_action :authorize!
    before_action :set_project, only: [:show, :update, :destroy]

    def index
      projects = current_user.projects.includes(:tasks)
      render json: projects.to_json(include: :tasks)
    end

    def show
      render json: @project.to_json(include: :tasks)
    end

    def create
      project = current_user.projects.build(project_params)
      if project.save
        render json: project, status: :created
      else
        render json: { errors: project.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def update
      if @project.update(project_params)
        render json: @project
      else
        render json: { errors: @project.errors.full_messages }, status: :unprocessable_entity
      end
    end

    def destroy
      @project.destroy
      head :no_content
    end

    private

    def set_project
      @project = current_user.projects.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      render json: { error: "Not found" }, status: :not_found
    end

    def project_params
      params.require(:project).permit(:title, :description)
    end
  end
end
