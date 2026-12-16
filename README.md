# RPT Advanced controller API

This service runs the existing loopback HTTPS listener and WebSocket transport in a separate process. The public URL, client certificates and proxy headers keep their current meanings. The station owns configuration, grants, admission, receipts, WebRTC sessions and the sample clock. The API has no store key or device access.

The API uses the controller's public route definitions and the installed `librptadvcontrollerapi.so.1` provider. The station supplies an authorized public observation for each read. The frontend uses it to render the response, ETag and discovery links. It keeps one public route inventory and OpenAPI document while the station's advertised capabilities match. Browser permissions and resource bodies belong to one response only.

Live status pages use the station's original capture, clock and cursor. They have no configuration ETag. An expired page returns 410 with a fresh snapshot link. A stream GET without a WebSocket upgrade returns 426 with the snapshot link. Reconnecting starts a new snapshot on the current station boot.

Account loss closes delegated browser status streams. Service subscriptions use their independent certificate policy. An admitted media session stays with the station while the API restarts. On recovery, use the original boot and request URL to read an outstanding receipt.

## Process lifetime

Systemd starts a dedicated `rpt-advanced-api` account. Readiness reports that the TLS listener can accept work. A five-second heartbeat checks its event loop and stops if the worker cannot schedule a task within two seconds. The watchdog deadline is 20 seconds. A missing station leaves the listener running. An unavailable station connection returns 503. After an interrupted request, clients look up the original receipt before taking further action. The frontend never retries a write.

Each TLS session authenticates its own connection to `/run/rpt-advanced-control/api.sock`. The two endpoints check kernel peer credentials before version negotiation. The station validates the certificate chain and the applicable browser proxy pins against its own trust policy. Once a status subscription is admitted it uses a dedicated stream. Reconnect to request a fresh snapshot.

## Provisioning

Installing the package creates the user and runtime directory and leaves the unit disabled. The operator must select a controller build with the private endpoint. The appliance provisioning step installs the reference controller drop-in from `examples/90-external-api.conf` and the marker `/etc/rpt_advanced/external-api` in a coordinated maintenance window.

The API unit reads the service document as a systemd credential. Provision its referenced server identity, client CA and certificate pins with the same `rpt-advanced.tls.` names as the original listener. Reserve `api-profile` for the service document. The station retains public client trust credentials, store keys and access to its independent recovery channels. Exclude server keys from the station and store keys from the API. Install the independent systemd drop-ins before switching owners of the public listener. Verify the CLI, browser access, subscription and authenticated reload before accepting a cutover.

To roll back, stop and disable the API, remove the selection marker and controller drop-in, restore the controller's TLS credential set and reload systemd. Restart the station in the maintenance window and verify its original URL and receipt history before removing the API package.

## Verification

The TLS fixtures come from the public controller. They use disposable keys, real process loss, a surviving station inbox and an independent status subscriber. The appliance integration test is responsible for the real ledger and recovery. See [the quality gate](QUALITY.md) for the required native checks.
