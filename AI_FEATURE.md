# AI listing description feature

## Interface and wiring

The listing form uses `DescriptionGenerator`, an interface with
`generate(DescriptionInput)` and `sendsDataOffDevice`. The Riverpod
`descriptionGeneratorProvider` supplies a cloud-first
`FallbackDescriptionGenerator` with `HttpDescriptionGenerator` and
`OfflineDescriptionGenerator` implementations. The feature is reachable from
the description field while creating or editing a listing.

## Data flow and consent

The cloud request is not made until the owner accepts the consent dialog. The
dialog explains that these listing fields leave the device: sub-city,
neighbourhood, rent, bedroom count, bathroom count and amenities. The request
does not include the account name, email or phone. Declining consent sends
nothing and leaves the form description unchanged. The request also includes
the selected language and a fixed instruction telling the model to use only
the supplied property facts.

The mobile app sends the request to `POST /api/generate-description` on the
Kiray Bet backend. The backend validates and bounds the fields, then calls the
configured Gemini model (`GEMINI_MODEL`, default `gemini-3.8-flash`) using the
server-side `GEMINI_API_KEY`. The backend does not intentionally persist the
request. The app never embeds the Gemini key.

## Preview and apply

Generated text appears in a preview with a machine-generated disclosure and a
reminder to review and edit it before publishing. The existing description
controller is updated only after the owner taps **Use description** or
**Replace description**. Closing the sheet leaves the controller untouched.

## Offline behavior, timeouts and errors

If the cloud call fails, `FallbackDescriptionGenerator` creates a local
English or Amharic template from the same fields. The local template makes no
network request. A safety refusal is kept as a refusal and is not bypassed by
the local fallback.

The mobile HTTP client uses `AppConfig.apiTimeout` (10 seconds). The backend
Gemini fetch has a 15-second abort timeout. The UI reports empty input,
timeout, refusal, network and invalid-response failures with retry guidance;
unexpected exceptions show a generic invalid-response message. The backend
also handles invalid input, missing server configuration, upstream failures
and Gemini safety refusals.

## Cost and limits

The offline template has no model API charge. A cloud generation uses the
project's Gemini API credential and may incur provider charges under the
project's current plan and usage. The app does not charge owners or show a
per-request price. No cost or quota guarantee is made here; the service owner
must monitor Gemini usage and configure provider-side limits. Request fields
and response length are bounded, but this app does not implement a per-user
quota or billing control.

Provider-side retention and handling are governed by Google's current API
terms and are not verifiable from this repository. The backend deployment and
its live Gemini credential must be configured separately.
