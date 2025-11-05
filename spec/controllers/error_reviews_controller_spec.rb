require 'rails_helper'

describe ErrorReviewsController, type: :controller do
  render_views

  describe 'GET #index' do
    before do
      sign_in create(:user)
    end

    it 'returns http success' do
      create(:error_review)
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    before do
      sign_in create(:user)
      @error_review = create(:error_review)
    end

    it 'returns http success' do
      get :show, params: { id: @error_review.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    # FIXME: Not really a controller test
    it 'creates a error_review' do
      expect { create(:error_review) }.to change(ErrorReview, :count).by(1)
    end

    # FIXME: expecting issues here in cases when a parent is required
    it 'returns successfully' do
      expect do
        post :create, params: { error_review: attributes_for(:error_review) }
      end.to change(ErrorReview, :count).by(1)
      expect(response).to be_successful
    end
  end

  describe 'GET edit' do
    before do
      sign_in create(:user)
    end

    it 'returns successfully' do
      get :edit, params: { id: create(:error_review) }
      expect(response).to be_successful
    end
  end

  describe 'POST update' do
    before do
      sign_in create(:user)
    end

    # FIXME: should really test an actual change, likely difficult to generalise though
    it 'updates the record' do
      error_review = create(:error_review)
      put :update, params: { id: error_review.to_param,
                             error_review: attributes_for(:error_review) }
      expect(response).to redirect_to error_review_path(error_review)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      error_review = create(:error_review)
      expect do
        post :destroy, params: { id: error_review }
      end.to change(ErrorReview, :count).by(-1)
    end
  end
end
