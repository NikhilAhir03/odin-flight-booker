require "test_helper"

class PassengerMailerTest < ActionMailer::TestCase
  test "confirmation email" do
    passenger = passengers(:ada)
    email = PassengerMailer.with(passenger: passenger).confirmation_email

    assert_equal [ "ada@example.com" ], email.to
    assert_equal "You have booked your ticket", email.subject
    assert_match "You're booked, Ada Lovelace!", email.text_part.body.to_s
    assert_match "SFO - San Francisco", email.html_part.body.to_s
  end
end
