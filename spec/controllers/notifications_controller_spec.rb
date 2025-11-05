require 'rails_helper'

describe NotificationsController, type: :controller do
  render_views

  describe 'GET #index' do
    before do
      sign_in create(:user)
    end

    it 'returns http success' do
      create(:notification)
      get :index
      expect(response).to be_successful
    end
  end

  describe 'GET #show' do
    before do
      sign_in create(:user)
      @notification = create(:notification)
    end

    it 'returns http success' do
      get :show, params: { id: @notification.id }
      expect(response).to be_successful
    end
  end

  describe 'POST create' do
    before do
      sign_in create(:user)
    end

    # FIXME: Not really a controller test
    it 'creates a notification' do
      expect { create(:notification) }.to change(Notification, :count).by(1)
    end

    # FIXME: expecting issues here in cases when a parent is required
    it 'returns successfully' do
      expect do
        post :create, params: { notification: attributes_for(:notification) }
      end.to change(Notification, :count).by(1)
      expect(response).to be_successful
    end
  end

  describe 'GET edit' do
    before do
      sign_in create(:user)
    end

    it 'returns successfully' do
      get :edit, params: { id: create(:notification) }
      expect(response).to be_successful
    end
  end

  describe 'POST update' do
    before do
      sign_in create(:user)
    end

    # FIXME: should really test an actual change, likely difficult to generalise though
    it 'updates the record' do
      notification = create(:notification)
      put :update, params: { id: notification.to_param,
                             notification: attributes_for(:notification) }
      expect(response).to redirect_to notification_path(notification)
    end
  end

  describe 'POST destroy' do
    before do
      sign_in create(:user)
    end

    it 'deletes the record' do
      notification = create(:notification)
      expect do
        post :destroy, params: { id: notification }
      end.to change(Notification, :count).by(-1)
    end
  end
end
