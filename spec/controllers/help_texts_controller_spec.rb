require 'rails_helper'

describe HelpTextsController, type: :controller do
  render_views

  describe 'GET #index' do
    before do
      sign_in create(:user)
    end

    it 'returns http success' do
      create(:help_text)
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    before do
      sign_in create(:user)
      @help_text = create(:help_text)
    end

    it 'returns http success' do
      get :show, params: { id: @help_text.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    # FIXME: Not really a controller test
    it 'creates a help_text' do
      expect { create(:help_text) }.to change(HelpText, :count).by(1)
    end

    # FIXME: expecting issues here in cases when a parent is required
    it 'returns successfully' do
      expect do
        post :create, params: { help_text: attributes_for(:help_text) }
      end.to change(HelpText, :count).by(1)
      expect(response).to be_successful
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

    # FIXME: should really test an actual change, likely difficult to generalise though
    it 'updates the record' do
      help_text = create(:help_text)
      put :update, params: { id: help_text.to_param,
                             help_text: attributes_for(:help_text) }
      expect(response).to redirect_to help_text_path(help_text)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      help_text = create(:help_text)
      expect do
        post :destroy, params: { id: help_text }
      end.to change(HelpText, :count).by(-1)
    end
  end
end
