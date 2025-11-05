require 'rails_helper'

describe ProjectsController, type: :controller do
  render_views

  describe 'GET #index' do
    before do
      sign_in create(:user)
    end

    it 'returns http success' do
      create(:project)
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    before do
      sign_in create(:user)
      @project = create(:project)
    end

    it 'returns http success' do
      get :show, params: { id: @project.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    # FIXME: Not really a controller test
    it 'creates a project' do
      expect { create(:project) }.to change(Project, :count).by(1)
    end

    # FIXME: expecting issues here in cases when a parent is required
    it 'returns successfully' do
      expect do
        post :create, params: { project: attributes_for(:project) }
      end.to change(Project, :count).by(1)
      expect(response).to be_successful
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

    # FIXME: should really test an actual change, likely difficult to generalise though
    it 'updates the record' do
      project = create(:project)
      put :update, params: { id: project.to_param,
                             project: attributes_for(:project) }
      expect(response).to redirect_to project_path(project)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      project = create(:project)
      expect do
        post :destroy, params: { id: project }
      end.to change(Project, :count).by(-1)
    end
  end
end
