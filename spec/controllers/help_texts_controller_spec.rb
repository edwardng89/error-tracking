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
        @help_text = create(:help_text)
    end

    it "returns http success" do
      get :show, params: { id: @help_text.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    it 'creates a help_text' do
      expect {
        create(:help_text) }.to change(HelpText, :count).by(1)
    end
  end

  describe 'GET edit' do
    before do
      sign_in create(:user)
    end

    it 'returns successfully' do
      get :edit, params: { id: create(:help_text) }
        expect(response).to be_successful
    end
  end

  describe 'POST update' do
    before do
      sign_in create(:user)
    end

    it 'updates the record' do
      help_text = create(:help_text)
      put :update, params:{ id: help_text.to_param, help_text: attributes_for(:help_text) }
                              expect(response).to redirect_to help_text_path(help_text)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      help_text = create(:help_text)
      expect {
        post :destroy, params: { id: help_text }
                               }.to change(HelpText, :count).by(-1)
    end
  end
