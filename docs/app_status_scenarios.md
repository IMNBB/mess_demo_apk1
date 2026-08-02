# App Status API Scenario Matrix

This document defines the scenarios that must pass before Flutter uses `GET /auth/app-status` for routing.

## Purpose

The app should ask the backend one question after login:

```text
Where should this user go now?
```

The backend should answer with:

```text
user
owner_context
customer_context
next_screen
```

Flutter should not make multiple business-decision calls during startup.

## Next Screen Values

```text
welcome
business_choice
mess_review
mess_rejected
owner_dashboard
join_request_pending
customer_dashboard
admin_dashboard
```

## Owner Scenarios

| Scenario | Backend State | Expected next_screen | Notes |
| --- | --- | --- | --- |
| New user, no mess | User exists, no `mess_owner` row | `business_choice` | User can choose Join Mess or Add Mess. |
| Mess submitted, pending | `mess_owner.user_id` exists, `is_verified=false`, `verification_status=pending` | `mess_review` | Show "Your mess is under verification." |
| Mess rejected | `mess_owner.user_id` exists, `verification_status=rejected` | `mess_rejected` | Show rejection reason and allow edit/resubmit later. |
| Mess verified | `mess_owner.user_id` exists, `is_verified=true`, `verification_status=verified` | `owner_dashboard` | Owner can manage mess. |
| Role still customer but mess pending | `user.role=customer`, mess row exists pending | `mess_review` | This is valid with current backend because role changes only after verification. |
| Role mess_owner but no mess row | `user.role=mess_owner`, no `mess_owner` row | error/fallback | Backend data inconsistency. Return safe error or `business_choice` with server log. |

## Customer Scenarios

| Scenario | Backend State | Expected next_screen | Notes |
| --- | --- | --- | --- |
| New customer, no requests | No active membership, no pending request | `business_choice` | User can join or add mess. |
| Only pending breakfast request | Pending request exists, no active memberships | `join_request_pending` | Show request-under-review screen. |
| Breakfast active only | Active membership exists | `customer_dashboard` | Show active service. |
| Breakfast active, lunch pending | At least one active membership and one pending request | `customer_dashboard` | Do not block user on pending screen. Dashboard can show pending lunch separately. |
| All requests rejected, no active membership | Rejected requests only | `business_choice` or rejected info screen | We should decide whether to show rejected history or let user search again. |
| Multiple active services | Breakfast/lunch/dinner active | `customer_dashboard` | Dashboard lists all active services. |
| Active monthly and active flexible | Active memberships exist in different package types | `customer_dashboard` | Dashboard groups by package/service. |

## Admin Scenario

| Scenario | Backend State | Expected next_screen | Notes |
| --- | --- | --- | --- |
| Admin login | `user.role=admin` | `admin_dashboard` | Admin flow is separate. |

## Priority Rules

Backend should decide `next_screen` in this order:

```text
1. If role is admin
   -> admin_dashboard

2. If mess_owner row exists for user_id
   -> verified: owner_dashboard
   -> pending: mess_review
   -> rejected: mess_rejected

3. If customer has any active memberships
   -> customer_dashboard

4. If customer has pending requests but no active memberships
   -> join_request_pending

5. Otherwise
   -> business_choice
```

## Reliability Checks

Backend should use the `user_id` from JWT, not from request body.

Recommended database checks:

```text
users.user_id
mess_owner.user_id
monthly_members.user_id
flexible_members.user_id
monthly_package_requests.user_id
flexible_package_requests.user_id
```

Recommended indexes:

```text
mess_owner.user_id
monthly_members.user_id
flexible_members.user_id
monthly_package_requests.user_id
flexible_package_requests.user_id
```

If one user can submit only one mess, `mess_owner.user_id` should be unique.

## Example Responses

### Pending Owner

```json
{
  "user": {
    "user_id": 10,
    "email": "owner@gmail.com",
    "first_name": "Ganesh",
    "last_name": "Patil",
    "role": "customer"
  },
  "owner_context": {
    "mess_id": 44,
    "mess_name": "Ganesh Mess",
    "is_verified": false,
    "verification_status": "pending"
  },
  "customer_context": null,
  "next_screen": "mess_review"
}
```

### Active Customer With Pending Lunch

```json
{
  "user": {
    "user_id": 21,
    "email": "customer@gmail.com",
    "first_name": "Amit",
    "last_name": "Jadhav",
    "role": "customer"
  },
  "owner_context": null,
  "customer_context": {
    "active_memberships": [
      {
        "mess_id": 10,
        "mess_name": "Sai Mess",
        "service_type": "breakfast",
        "package_type": "monthly",
        "member_id": 88
      }
    ],
    "pending_requests": [
      {
        "mess_id": 10,
        "mess_name": "Sai Mess",
        "service_type": "lunch",
        "package_type": "monthly",
        "request_id": 55
      }
    ],
    "rejected_requests": []
  },
  "next_screen": "customer_dashboard"
}
```

## Test Pass Rule

Before Flutter routing depends on this API, each scenario above should have either:

- a backend unit test,
- an integration test,
- or a manually verified API response from seeded data.

