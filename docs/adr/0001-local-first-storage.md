# Local-first storage with replaceable platform boundaries

Tictac v1 is personal, offline, and account-free, so Tasks live in a local SQL database and Image Attachments live in app-private files, with notification, image-selection, and file-storage platform APIs isolated behind interfaces. This avoids backend, authentication, and synchronization complexity; preserves the offline privacy guarantee; and lets platform implementations change without rewriting domain rules.

## Considered Options

- **Accounts with backend storage and cloud sync**: rejected for v1 because it introduces infrastructure cost, authentication, conflict resolution, network failure modes, and additional privacy obligations before multi-device access is a product requirement.

## Consequences

Uninstalling the app or losing the device can erase user data because backup and restore are outside v1. Schema migrations must preserve local data across upgrades, and missing image files must not make Tasks unreadable. Adding sync later will require a deliberate migration design rather than a simple server upload.
