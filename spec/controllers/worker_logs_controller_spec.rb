require 'rails_helper'

describe WorkerLogsController, type: :controller do
  render_views

  describe 'GET #index' do
    before do
      sign_in create(:user)
    end

    it 'returns http success' do
      create(:worker_log)
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    before do
      sign_in create(:user)
      @worker_log = create(:worker_log)
    end

    it 'returns http success' do
      get :show, params: { id: @worker_log.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    # FIXME: Not really a controller test
    it 'creates a worker_log' do
      expect { create(:worker_log) }.to change(WorkerLog, :count).by(1)
    end

    # FIXME: expecting issues here in cases when a parent is required
    it 'returns successfully' do
      expect do
        post :create, params: { worker_log: attributes_for(:worker_log) }
      end.to change(WorkerLog, :count).by(1)
      expect(response).to be_successful
    end
  end

  describe 'GET edit' do
    before do
      sign_in create(:user)
    end

    it 'returns successfully' do
      get :edit, params: { id: create(:worker_log) }
      expect(response).to be_successful
    end
  end

  describe 'POST update' do
    before do
      sign_in create(:user)
    end

    # FIXME: should really test an actual change, likely difficult to generalise though
    it 'updates the record' do
      worker_log = create(:worker_log)
      put :update, params: { id: worker_log.to_param,
                             worker_log: attributes_for(:worker_log) }
      expect(response).to redirect_to worker_log_path(worker_log)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      worker_log = create(:worker_log)
      expect do
        post :destroy, params: { id: worker_log }
      end.to change(WorkerLog, :count).by(-1)
    end
  end
end
