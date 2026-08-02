# Add Mess Form Plan

This document maps the backend `POST /mess/create` request into a simple Flutter form for mess owners.

## Backend Endpoint

```text
POST /mess/create
```

## Draft And Submit Decision

Use a server-side JSON draft for owner signup and Add Mess form progress.

```text
Signup with account_type = owner -> backend creates one mess_owner_drafts row.
Each completed Add Mess step calls a draft endpoint.
Backend stores that step under draft_data JSON and marks is_submitted = true.
Final submit converts the draft JSON into the existing mess create flow.
Successful final submit opens MessReviewScreen.
```

If the user closes or reinstalls the app before final submit:

```text
Login -> /auth/app-status
Backend finds active owner draft by user_id.
App opens the correct Add Mess step using owner_draft_context.current_step.
```

Reason:

- Local draft is not reliable after reinstall or phone change.
- Draft table keeps form progress tied to user_id.
- JSON keeps the first version simple without many draft-specific tables.
- Keep `mess_owner` creation as a final-submit action.
- Use `/auth/app-status` after login for draft, pending, verified, and customer states.

Current backend rule:

```text
Signup as owner intent does not make the user a verified mess owner.
While draft is active, the user remains a normal customer user.
After final submit, a mess row is created with verification_status = pending.
After admin verification, the user role becomes mess_owner.
```

Draft JSON shape:

```text
draft_data = {
  basic_details: { is_submitted: true/false, data: {...} },
  service_options: { is_submitted: true/false, data: {...} },
  timings: { is_submitted: true/false, data: {...} },
  packages: { is_submitted: true/false, data: {...} }
}
```

Backend endpoints:

```text
GET /mess/draft
PATCH /mess/draft/basic
PATCH /mess/draft/services
PATCH /mess/draft/timings
PATCH /mess/draft/packages
POST /mess/draft/submit
```

## Backend Request Fields

```text
mess_name
mess_address
mess_description
mess_phone
mess_city
mess_pincode

food_service_id[]
food_service_type_id[]
food_veg_non_veg_type_id[]

service_timings[]
food_type_off_days[]

package_type_id[]
monthly_packages_config[]
flexible_packages_config[]
```

## Master Values

Food services, called meal times in UI:

```text
1 = Breakfast
2 = Lunch
3 = Dinner
```

Veg/non-veg:

```text
0 = Veg
1 = Non-Veg
```

Service type:

```text
1 = Dine-in
2 = Delivery
```

Package type:

```text
1 = Monthly
2 = Flexible
```

## Recommended User-Friendly Flow

Do not show one giant form. Use a step-by-step form.

```text
Step 1: Basic Mess Details
Step 2: Food And Service Options
Step 3: Timings And Weekly Off Days
Step 4: Package Setup
Step 5: Review And Send For Verification
```

Reason:

- Mess owners may not be comfortable with complex app forms.
- Smaller steps reduce confusion.
- Validation messages can be shown near the field.
- The user can understand progress clearly.

## Step 1: Basic Mess Details

Fields:

```text
Mess name
Mess phone number
Mess address
City
Pincode
Short description
```

Validation:

```text
Mess name: required, minimum 3 characters
Phone: required, Indian mobile number, starts with 6/7/8/9, exactly 10 digits
Address: required
City: required, letters and spaces only
Pincode: required, exactly 6 digits
Description: required, simple text
```

UI notes:

- Use normal text fields.
- Use numeric keyboard for phone and pincode.
- Keep description as a larger text box.
- Avoid technical labels like `mess_pincode`.

## Step 2: Food And Service Options

Fields:

```text
Which meals do you provide?
- Breakfast
- Lunch
- Dinner

What type of food?
- Veg
- Non-Veg

How do you serve food?
- Dine-in
- Delivery
```

Backend mapping:

```text
selected meals -> food_service_id[]
selected veg/non-veg -> food_veg_non_veg_type_id[]
selected serving types -> food_service_type_id[]
```

Validation:

```text
Select at least one meal.
Select at least one food type.
Select at least one serving type.
```

UI notes:

- Use checkbox tiles or selectable cards.
- Show familiar words, not IDs.
- Keep icons simple, but do not over-decorate.

## Step 3: Timings And Weekly Off Days

For every selected meal, ask:

```text
Start time
End time
Weekly off days
```

Backend mapping:

```text
service_timings[]:
  food_type_id
  start_time
  end_time

food_type_off_days[]:
  food_type_id
  off_day
```

Validation:

```text
Each selected meal must have timing.
Start time must be before end time.
Off day must be a valid weekday.
A meal cannot be off all 7 days.
```

UI notes:

- Use time picker, not manual typing.
- Use weekday chips for off days.
- Example text: "Breakfast time" instead of "food_type_id 1 timing".

## Step 4: Package Setup

Fields:

```text
Which packages do you offer?
- Monthly
- Flexible
```

If Monthly is selected:

For each selected meal, ask:

```text
Monthly meal coins
Can unused coins carry forward?
Carry forward limit
Can monthly plan be extended?
Extra extension days
```

Backend mapping:

```text
monthly_packages_config[]:
  package_type_id = 1
  food_type_id
  monthly_coins
  is_carry_forward
  carry_forward_points
  is_extendable
  extended_days
```

If Flexible is selected:

For each selected meal, create:

```text
flexible_packages_config[]:
  package_type_id = 2
  food_type_id
```

Validation:

```text
Select at least one package type.
If Monthly selected, monthly config is required.
If Flexible selected, flexible config is required.
Monthly coins must be greater than 0.
If carry forward is off, carry forward points must be 0.
If carry forward is on, carry forward points must be greater than 0.
Carry forward points cannot be greater than monthly coins.
If extension is off, extended days must be 0.
If extension is on, extended days must be greater than 0.
```

UI notes:

- Hide advanced fields unless the toggle is on.
- Use simple toggles:
  - "Allow carry forward?"
  - "Allow extra days?"
- Do not show flexible config as a separate complex form. It only needs selected meals.

## Step 5: Review And Send For Verification

Show:

```text
Mess basic details
Selected meals
Food type
Service type
Timings
Off days
Package setup
```

Button:

```text
Send for verification
```

After successful submission:

```text
Show MessReviewScreen
Backend draft_status becomes submitted.
Backend creates mess_owner row with verification_status = pending.
Login/app reopen routes to mess_review through /auth/app-status.
```

## Screen State Plan

Recommended Riverpod state:

```text
AddMessFormController
AddMessFormState
```

Why:

- The form has many steps.
- Multiple widgets need the same selected meals/package choices.
- `setState` in one large screen would become hard to manage.
- Riverpod lets us rebuild only the step/widgets that depend on changed state.

Widgets:

```text
AddMessStartScreen
AddMessFormScreen
AddMessStepHeader
BasicMessDetailsStep
FoodServiceOptionsStep
TimingOffDayStep
PackageSetupStep
AddMessReviewStep
```

## Localization Keys

Use keys like:

```text
addMess.basic.title
addMess.basic.messName
addMess.basic.phone
addMess.basic.address
addMess.basic.city
addMess.basic.pincode
addMess.basic.description

addMess.options.title
addMess.options.meals
addMess.options.foodType
addMess.options.serviceType

addMess.timings.title
addMess.timings.startTime
addMess.timings.endTime
addMess.timings.offDays

addMess.packages.title
addMess.packages.monthly
addMess.packages.flexible
addMess.packages.monthlyCoins
addMess.packages.carryForward
addMess.packages.carryForwardLimit
addMess.packages.extendable
addMess.packages.extendedDays

addMess.review.title
addMess.review.submit
```

## Language Support

The Add Mess form should support:

```text
English
Hindi
Marathi
```

Important:

- The user should be able to change language while filling this form.
- For now this can be screen/form-level language support.
- Later settings can save global app language.

## Open Decisions

Before coding, confirm:

```text
1. Should mess city allow only letters/spaces, or allow names like Navi Mumbai, Pune-2?
2. Should description have minimum length, for example 10 characters?
3. Should monthly coins default values be suggested, such as breakfast 30, lunch 30, dinner 30?
4. Do owners usually offer all selected meals under both Monthly and Flexible, or should they choose per package?
5. Should owner signup directly open Add Mess form, or show a short owner-start screen first?
```
