require 'rails_helper'

describe ErrorCategoriesController, type: :controller do
  render_views

  describe 'GET #index' do
    before do
      sign_in create(:user)
    end

    it 'returns http success' do
      create(:error_category)
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    before do
      sign_in create(:user)
      @error_category = create(:error_category)
    end

    it 'returns http success' do
      get :show, params: { id: @error_category.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    # FIXME: Not really a controller test
    it 'creates a error_category' do
      expect { create(:error_category) }.to change(ErrorCategory, :count).by(1)
    end

    # FIXME: expecting issues here in cases when a parent is required
    it 'returns successfully' do
      expect do
        post :create, params: { error_category: attributes_for(:error_category) }
      end.to change(ErrorCategory, :count).by(1)
      expect(response).to be_successful
    end
  end

  describe 'GET edit' do
    before do
      sign_in create(:user)
    end

    it 'returns successfully' do
      get :edit, params: { id: create(:error_category) }
      expect(response).to be_successful
    end
  end

  describe 'POST update' do
    before do
      sign_in create(:user)
    end

    # FIXME: should really test an actual change, likely difficult to generalise though
    it 'updates the record' do
      error_category = create(:error_category)
      put :update, params: { id: error_category.to_param,
                             error_category: attributes_for(:error_category) }
      expect(response).to redirect_to error_category_path(error_category)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      error_category = create(:error_category)
      expect do
        post :destroy, params: { id: error_category }
      end.to change(ErrorCategory, :count).by(-1)
    end
  end
end
