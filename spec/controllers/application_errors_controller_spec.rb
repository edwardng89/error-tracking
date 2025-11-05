require 'rails_helper'

describe ApplicationErrorsController, type: :controller do
  render_views

  describe 'GET #index' do
    before do
      sign_in create(:user)
    end

    it 'returns http success' do
      create(:application_error)
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    before do
      sign_in create(:user)
      @application_error = create(:application_error)
    end

    it 'returns http success' do
      get :show, params: { id: @application_error.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    # FIXME: Not really a controller test
    it 'creates a application_error' do
      expect { create(:application_error) }.to change(ApplicationError, :count).by(1)
    end

    # FIXME: expecting issues here in cases when a parent is required
    it 'returns successfully' do
      expect do
        post :create, params: { application_error: attributes_for(:application_error) }
      end.to change(ApplicationError, :count).by(1)
      expect(response).to be_successful
    end
  end

  describe 'GET edit' do
    before do
      sign_in create(:user)
    end

    it 'returns successfully' do
      get :edit, params: { id: create(:application_error) }
      expect(response).to be_successful
    end
  end

  describe 'POST update' do
    before do
      sign_in create(:user)
    end

    # FIXME: should really test an actual change, likely difficult to generalise though
    it 'updates the record' do
      application_error = create(:application_error)
      put :update, params: { id: application_error.to_param,
                             application_error: attributes_for(:application_error) }
      expect(response).to redirect_to application_error_path(application_error)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      application_error = create(:application_error)
      expect do
        post :destroy, params: { id: application_error }
      end.to change(ApplicationError, :count).by(-1)
    end
  end
end
