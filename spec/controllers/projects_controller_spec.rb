  render_views

  describe "GET #index" do
    before do
      sign_in create(:user)
    end

    it "returns http success" do
      get :index
      expect(response).to be_successful
    end
   end

  describe "GET #show" do
    before do
      sign_in create(:user)
        @project = create(:project)
    end

    it "returns http success" do
      get :show, params: { id: @project.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    it 'creates a project' do
      expect {
        create(:project) }.to change(Project, :count).by(1)
    end
  end

  describe 'GET edit' do
    before do
      sign_in create(:user)
    end

    it 'returns successfully' do
      get :edit, params: { id: create(:project) }
        expect(response).to be_successful
    end
  end

  describe 'POST update' do
    before do
      sign_in create(:user)
    end

    it 'updates the record' do
      project = create(:project)
      put :update, params:{ id: project.to_param, project: attributes_for(:project) }
                              expect(response).to redirect_to project_path(project)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      project = create(:project)
      expect {
        post :destroy, params: { id: project }
                               }.to change(Project, :count).by(-1)
    end
  end
