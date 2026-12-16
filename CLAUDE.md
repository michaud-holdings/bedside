# Bedside — working notes

- `docs/protocol.md` is the source of truth for the base. Do not guess a
  command; every byte there is from tested vectors.
- Movement is a HELD button: repeat the frame every 100 ms while pressed.
  A single frame moves the motor for an instant.
- Most beds accept one Bluetooth connection. Disconnect when backgrounded,
  and offer a visible disconnect so Saatva's app can connect.
- The installation (five kinds, see protocol.md) is chosen by the person,
  never guessed from the advertisement.
- Firmness is unknown. Do not stub a firmness screen that pretends to work.
- `THIRD_PARTY_NOTICES.md` ships with the app (MIT requirement).
- Ask before adding any dependency.
