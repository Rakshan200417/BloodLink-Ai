# Architectural & Design Decisions

## 2026-11-14: Direct Account Activation for Donors and Requesters
- **Context**: Local development lacks live telecom SMS gateway credentials (Twilio/Firebase paid telecom quota). Requiring manual OTP verification caused UX friction and confusion during local signups.
- **Decision**: Set `phoneVerified = true` upon successful registration in `AuthService.registerDonor` and `AuthService.registerRequester`, and navigate directly to `/donor` and `/requester` dashboards immediately upon signup. OTP verification route `/verify-otp` remains available for explicitly requested verification flows.

