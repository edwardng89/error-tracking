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
        @worker = create(:worker)
    end

    it "returns http success" do
      get :show, params: { id: @worker.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    it 'creates a worker' do
      expect {
        create(:worker) }.to change(Worker, :count).by(1)
    end
  end

  describe 'GET edit' do
    before do
      sign_in create(:user)
    end

    it 'returns successfully' do
      get :edit, params: { id: create(:worker) }
        expect(response).to be_successful
    end
  end

  describe 'POST update' do
    before do
      sign_in create(:user)
    end

    it 'updates the record' do
      worker = create(:worker)
      put :update, params:{ id: worker.to_param, worker: attributes_for(:worker) }
                              expect(response).to redirect_to worker_path(worker)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      worker = create(:worker)
      expect {
        post :destroy, params: { id: worker }
                               }.to change(Worker, :count).by(-1)
    end
  end
