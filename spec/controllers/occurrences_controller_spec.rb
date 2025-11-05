require 'rails_helper'

describe OccurrencesController, type: :controller do
  render_views

  describe 'GET #index' do
    before do
      sign_in create(:user)
    end

    it 'returns http success' do
      create(:occurrences)
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    before do
      sign_in create(:user)
      @occurrences = create(:occurrences)
    end

    it 'returns http success' do
      get :show, params: { id: @occurrences.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    # FIXME: Not really a controller test
    it 'creates a occurrences' do
      expect { create(:occurrences) }.to change(Occurrences, :count).by(1)
    end

    # FIXME: expecting issues here in cases when a parent is required
    it 'returns successfully' do
      expect do
        post :create, params: { occurrences: attributes_for(:occurrences) }
      end.to change(Occurrences, :count).by(1)
      expect(response).to be_successful
    end
  end

  describe 'GET edit' do
    before do
      sign_in create(:user)
    end

    it 'returns successfully' do
      get :edit, params: { id: create(:occurrences) }
      expect(response).to be_successful
    end
  end

  describe 'POST update' do
    before do
      sign_in create(:user)
    end

    # FIXME: should really test an actual change, likely difficult to generalise though
    it 'updates the record' do
      occurrences = create(:occurrences)
      put :update, params: { id: occurrences.to_param,
                             occurrences: attributes_for(:occurrences) }
      expect(response).to redirect_to occurrences_path(occurrences)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      occurrences = create(:occurrences)
      expect do
        post :destroy, params: { id: occurrences }
      end.to change(Occurrences, :count).by(-1)
    end
  end
end
