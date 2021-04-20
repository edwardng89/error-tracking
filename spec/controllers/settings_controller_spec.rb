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
        @setting = create(:setting)
    end

    it "returns http success" do
      get :show, params: { id: @setting.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    it 'creates a setting' do
      expect {
        create(:setting) }.to change(Setting, :count).by(1)
    end
  end

  describe 'GET edit' do
    before do
      sign_in create(:user)
    end

    it 'returns successfully' do
      get :edit, params: { id: create(:setting) }
        expect(response).to be_successful
    end
  end

  describe 'POST update' do
    before do
      sign_in create(:user)
    end

    it 'updates the record' do
      setting = create(:setting)
      put :update, params:{ id: setting.to_param, setting: attributes_for(:setting) }
                              expect(response).to redirect_to setting_path(setting)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      setting = create(:setting)
      expect {
        post :destroy, params: { id: setting }
                               }.to change(Setting, :count).by(-1)
    end
  end
