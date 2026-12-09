# frozen_string_literal: true

require 'spec_helper'

describe 'events/member_joined_channel' do
  include_context 'event'

  let(:event) do
    {
      type: 'member_joined_channel',
      team: team.team_id,
      user: team.bot_user_id,
      channel: 'channel_id',
      inviter: 'iviter_id'
    }
  end

  before do
    allow_any_instance_of(Slack::Web::Client).to receive(:conversations_info)
  end

  it 'posts a welcome message' do
    expect_any_instance_of(Slack::Web::Client).to receive(:chat_postMessage).with(
      channel: 'channel_id', text: /Hi there!/
    )

    expect do
      post '/api/slack/event', event_envelope
      expect(last_response.status).to eq 201
      expect(JSON.parse(last_response.body)).to eq('ok' => true)
    end.to change(Channel, :count).by(1)
  end

  context 'when the bot is already a member of a channel' do
    let!(:channel) { Fabricate(:channel, team: team, channel_id: 'channel_id') }

    it 'welcomes the bot again' do
      expect_any_instance_of(Slack::Web::Client).to receive(:chat_postMessage).with(
        hash_including(channel: 'channel_id')
      )

      expect do
        post '/api/slack/event', event_envelope
        expect(last_response.status).to eq 201
        expect(JSON.parse(last_response.body)).to eq('ok' => true)
      end.not_to change(Channel, :count)
    end
  end

  context 'with an unknown team' do
    before do
      event[:team] = 'unknown_team_id'
    end

    it 'ignores the event' do
      allow(SlackGamebot::Api::Middleware.logger).to receive(:info)
      post '/api/slack/event', event_envelope
      expect(last_response.status).to eq 201
      expect(JSON.parse(last_response.body)).to eq('ok' => false)
      expect(SlackGamebot::Api::Middleware.logger).to have_received(:info).with(/Cannot find team with ID unknown_team_id/)
    end
  end
end
