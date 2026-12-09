# frozen_string_literal: true

require 'spec_helper'

describe SlackRubyBotServer::Config do
  # Team#welcome_dm! opens a direct message with the user who installed the bot through conversations.open.
  it 'requests im:write to open a direct message with the installing user' do
    expect(described_class.oauth_scope).to include('im:write')
  end
end
