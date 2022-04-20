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
        @email_template = create(:email_template)
    end

    it "returns http success" do
      get :show, params: { id: @email_template.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    it 'creates a email_template' do
      expect {
        create(:email_template) }.to change(EmailTemplate, :count).by(1)
    end
  end

  describe 'GET edit' do
    before do
      sign_in create(:user)
    end

    it 'returns successfully' do
      get :edit, params: { id: create(:email_template) }
        expect(response).to be_successful
    end
  end

  describe 'POST update' do
    before do
      sign_in create(:user)
    end

    it 'updates the record' do
      email_template = create(:email_template)
      put :update, params:{ id: email_template.to_param, email_template: attributes_for(:email_template) }
                              expect(response).to redirect_to email_template_path(email_template)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      email_template = create(:email_template)
      expect {
        post :destroy, params: { id: email_template }
                               }.to change(EmailTemplate, :count).by(-1)
    end
  end
