##
# Overrides Mosaico controller to add extra params
load Mosaico::Engine.root.join('app/controllers/mosaico/projects_controller.rb')
Mosaico::ProjectsController.class_eval do
  before_action :set_email_template
  def create
    project = Mosaico::Project.new(project_params)
    project.email_template_id = params[:email_template_id]
    if project.save
      render json: { project_id: project.id }, status: :created
    else
      render json: { project_id: nil }, status: 422
    end
  end

  private

  def project_params
    params.permit(
      :metadata,
      :content,
      :html,
      :template_name,
      :email_template_id
    )
  end

  ##
  # Set template for mosaico project
  # @return (Object)
  def set_email_template
    @email_template =
      Mosaico::Project.find_by(id: params[:id])&.email_template ||
        EmailTemplate.find_by(id: params[:email_template_id])
  end
end
