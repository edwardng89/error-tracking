require 'rails_helper'

describe WorkersController, type: :controller do
  render_views

  describe 'GET #index' do
    before do
      sign_in create(:user)
    end

    it 'returns http success' do
      create(:worker)
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    before do
      sign_in create(:user)
      @worker = create(:worker)
    end

    it 'returns http success' do
      get :show, params: { id: @worker.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    # FIXME: Not really a controller test
    it 'creates a worker' do
      expect { create(:worker) }.to change(Worker, :count).by(1)
    end

    # FIXME: expecting issues here in cases when a parent is required
    it 'returns successfully' do
      expect do
        post :create, params: { worker: attributes_for(:worker) }
      end.to change(Worker, :count).by(1)
      expect(response).to be_successful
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

    # FIXME: should really test an actual change, likely difficult to generalise though
    it 'updates the record' do
      worker = create(:worker)
      put :update, params: { id: worker.to_param,
                             worker: attributes_for(:worker) }
      expect(response).to redirect_to worker_path(worker)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      worker = create(:worker)
      expect do
        post :destroy, params: { id: worker }
      end.to change(Worker, :count).by(-1)
    end
  end
end
