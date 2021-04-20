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
        @application = create(:application)
    end

    it "returns http success" do
      get :show, params: { id: @application.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    it 'creates a application' do
      expect {
        create(:application) }.to change(Application, :count).by(1)
    end
  end

  describe 'GET edit' do
    before do
      sign_in create(:user)
    end

    it 'returns successfully' do
      get :edit, params: { id: create(:application) }
        expect(response).to be_successful
    end
  end

  describe 'POST update' do
    before do
      sign_in create(:user)
    end

    it 'updates the record' do
      application = create(:application)
      put :update, params:{ id: application.to_param, application: attributes_for(:application) }
                              expect(response).to redirect_to application_path(application)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      application = create(:application)
      expect {
        post :destroy, params: { id: application }
                               }.to change(Application, :count).by(-1)
    end
  end
