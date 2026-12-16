# The bed protocol: what is known, and what is not

Written 2026-12-16, from the open-source projects the owner asked for.
Everything below is **measured from source**, not inferred. The one thing
that is NOT settled is at the bottom, and it is half the app.

---

## The headline

**The adjustable base can be controlled without ever reverse-engineering
anything.** The protocol is documented, tested, and under a licence that
permits use in a closed App Store app.

The firmness half — the Solaire air mattress itself — **is not covered by
any project found**, and remains unknown.

---

## Licence: MIT, which is the best case

`kristofferR/ha-adjustable-bed` is **MIT**, "Copyright (c) 2026
kristofferR".

That matters more than it sounds. MIT permits use in a closed, paid app,
including one published under somebody else's developer account, with one
obligation: **the copyright notice and permission notice must ship with
it**. In an iOS app that means a licences screen or an acknowledgements
section — the usual "Open source licences" row in settings.

Had it been GPL, lifting the command tables into an App Store binary would
have been a real problem. It is not.

**What is still worth doing**: the command tables are facts about a bed,
and reading them as facts rather than copying the Python wholesale is both
cleaner and unambiguous. The app will be Dart; nothing needs to be
transliterated.

---

## The bases are Leggett & Platt, speaking Richmat

Saatva do not make the bases: they are "made and assembled by trusted
manufacturer Leggett & Platt" (Saatva's own product page). The controller
is a **Richmat** receiver, driven over the "Richmat 6E" protocol — not
Okin, which is the other common family.

## GATT

| | |
|---|---|
| Service | `0000fee9-0000-1000-8000-00805f9b34fb` |
| Write characteristic | `d44bc439-abfd-45a2-b575-925416129600` |
| Scanned for | both of the above |

Both are advertised, so the bed is discoverable by service UUID.

## The frame

```
6E 01 <side> <code> <sum8>
```

* `sum8` is the **low byte of the sum of the four bytes before it**.
* `side` is `00` or `01`. It only matters on a split-top installation.
* `code 6E` is the release (STOP) frame.

Checked against the project's own test vectors, which are the literals its
Saatva support is tested with:

| Action | Frame |
|---|---|
| head up | `6e 01 00 24 93` |
| head down | `6e 01 00 25 94` |
| **right** head up | `6e 01 01 24 94` |
| **right** head down | `6e 01 01 25 95` |
| foot up | `6e 01 00 26 95` |
| foot down | `6e 01 00 27 96` |
| flat | `6e 01 00 31 a0` |
| zero gravity | `6e 01 00 45 b4` |
| anti-snore | `6e 01 00 46 b5` |
| TV | `6e 01 00 58 c7` |
| memory 1 save / recall | `6e 01 00 2b 9a` / `6e 01 00 2e 9d` |
| memory 2 save / recall | `6e 01 00 2c 9b` / `6e 01 00 2f 9e` |
| head massage up / down | `6e 01 00 4c bb` / `6e 01 00 4d bc` |
| foot massage up / down | `6e 01 00 4e bd` / `6e 01 00 4f be` |
| massage on/off | `6e 01 00 5d cc` |
| massage mode | `6e 01 00 48 b7` |
| massage timer 10 / 20 min | `6e 01 00 5f ce` / `6e 01 00 63 d2` |
| under-bed light | `6e 01 00 3c ab` |

## Which buttons exist depends on the model

* **Adjustable Base (BT2000)**: head up/down, feet up/down, flat, zero-G,
  anti-snore, two memory presets.
* **Adjustable Base Plus (BT3000)**: all of the above **plus** TV preset,
  massage (head, foot, mode, on/off, 10/20-minute timer) and the under-bed
  light.

## Five installations, and the app must ask which

The project does not guess this from the advertisement — it makes the
member choose, and so must ours:

1. Adjustable Base: standard
2. Adjustable Base: split (two receivers)
3. Adjustable Base Plus: standard
4. Adjustable Base Plus: split (two receivers)
5. Adjustable Base Plus: **split top (one receiver)**

**Split top is the one that behaves differently.** One receiver drives
both sides, so a head command is sent **twice, once per side byte**, while
the legs are shared and sent once. That is why the per-side frames are in
the table above. On the two-receiver installations each side is a separate
Bluetooth device and the side byte stays `00`.

Given a **split king Solaire**, the likely answer is #4 or #5, and
**Upper-Flex** is the clue: Saatva's own page says the Upper-Flex base
"pairs exclusively with our Solaire Adjustable Firmness ... Upper-Flex
mattress sizes". Upper-Flex points at split top. **This has to be
confirmed on the bed, not assumed** — the project's own warning is that
retail model names do not identify a Bluetooth protocol.

## Timing, which is where a naive implementation goes wrong

* **Movement is a held button, not a command.** Head and foot codes
  (`0x24`–`0x27`) are **repeated every 100 ms** for as long as the button
  is held. Send one and the motor moves for an instant.
* Motor frames are written **without** a response; everything else is
  written **with** one.
* The base **stops on its own when the frames stop** — there is no release
  frame needed for Saatva, unlike some Richmat beds.
* Pacing is measured from the start of the write, not the end.

## One hard constraint on the product

**Most beds accept only one Bluetooth connection at a time.** So this app
and the Saatva app cannot both be connected: whichever holds the
connection wins, and the other has to be disconnected first. That is worth
designing for rather than discovering — a "disconnect" control, and not
holding the connection open when the app is backgrounded.

---

## What is NOT known: firmness

Everything above is the **base**. The Solaire air mattress — the firmness
control, which is the owner's other half and arguably the main one — is
**not supported by any project found**, and nothing in that repository
mentions Saatva firmness.

What the same project does cover for *other* air beds is instructive:
SleepIQ (Sleep Number) and Personal Comfort are handled as their own
systems. Air-chamber beds are often **not** BLE at all but a Wi-Fi or
cloud API, which is a completely different piece of work and carries an
account and a terms-of-service question with it.

So the honest position:

* The base half can be built now, from facts, and tested against the bed.
* The firmness half needs discovery work **with the bed present** — either
  watching what the Saatva app does on the network, or scanning for a
  second BLE peripheral. Neither can be done from here.

**The sensible build order follows from that**: ship the base control
first, with the firmness screen absent rather than stubbed, and treat
firmness as its own piece of work once there is something to go on.

---

## Still needed before any code lands

1. **A repository.** This session cannot create one — it is locked to the
   repos it was given. An empty repo under `michaud-holdings`, named
   whatever the app ends up being called.
2. **The name.** "Solaire" is Saatva's own product name, which is a poor
   choice for an app that replaces theirs and is published under somebody
   else's account. "Cradle" is crowded with baby trackers on the App
   Store. Undecided.
3. **Which of the five installations** the bed actually is.
