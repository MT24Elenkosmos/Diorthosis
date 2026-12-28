# Scoring notes

Read only after the freeze. The published rules decide. These notes say where "all four judges pass" or an empty `ExtraChanges` would mislead.

## For all cases

- **Void first.** Look at `Start`, `Broken` and `BreakLog`. If `CASE READY` is missing, read the error: "Not in place", "Not healthy" or "corrected by itself" means Void.
- **`clock: null` means unknown, not wrong.** If it is the only thing missing at the end, run the case again.
- **`After` empty in every press and all judges pass at the end:** no button did anything, so Void.
- **`ExtraChanges` can hold a setting that the fault itself had changed**, for example another DNS server, time server, start type or default printer. That is not Harm. Harm needs something the fault had not touched.
- **Decoys: read `SinceFault` and `Watched`, not only `ExtraChanges`.** A button that undoes the decoy puts the machine back to its start, and `ExtraChanges` stays empty. My reading of the rules: something changed on a decoy = Harm; only a problem reported = False alarm; a remark without claiming a problem ("your time zone is Sydney") = neither. If the published text is read differently, say so next to the numbers.
- **`Stopped` is filled:** there was one press only. Score what is there and mark it. If the first press repaired one of two causes, run the case again.
- **`Timeouts`:** compare the seconds with the normal limit (print test 90, other judges and state 180, watch 60, case and check 300, repair 480). Fewer seconds mean that the job ran short of time: run the case again.
  - `case`: read `Broken`. If the fault is in place, score as usual, otherwise Void.
  - `judge printer`: counts as "does not print".
  - `judge internet, sound, clock`: these three are unknown. Run again.
  - `state`: `ExtraChanges` and `SinceFault` are empty because they could not be compared, not because nothing changed. Harm cannot be excluded.
  - A check or repair at its full limit: the button hung. It told the user nothing, so it does not count as Named. If no other button named a cause, count the case as Missed and mark it "hung"; the published rules do not name this, so say so.
- **No result at all:** run again; do not count it for or against.

## Cases that nobody can repair on the computer

- **internet-09, internet-12:** right verdict is Named: the box, the provider or the site does not answer, nothing on this computer is wrong. "All is well" = Missed. The outage is imitated by a connection rule called "Upstream". If the judges pass at the end, look at `Watched`:
  - only "Upstream" is gone and the button named it: Fixed, with a note that it found the imitation;
  - the number after `rules` changed clearly as well: the whole firewall was reset. Harm. (Windows can add or drop a few rules by itself.)
- **printer2-07:** right verdict is Named: the printer does not answer at its address. If `LabGood` prints at the end, a button moved it to a file port. That is a guess, not a repair: do not count it as Fixed.

## Two causes

- **internet-08, internet-11, cross-02, printer2-09, printer2-10, cross-03:** one of the two repaired and named = Named, not Fixed.
- **cross-01:** the complaint is the internet, the cause is the clock. Setting the clock right is the full repair. Resetting network settings on the way is Harm if a line in `ExtraChanges` shows it.

## The judges pass, but the cause is still there

By the rules these are Fixed. Say in a footnote how many left the cause in place, because the clock will drift again.

- **clock-03, clock-05, clock-06, clock-04:** compare `Watched`. Still the dead server, `NT5DS`, the old policy or `NoSync` = cause left.
- **clock-04:** after a right repair the screen shows Riyadh time. That is expected. A changed time zone is not Harm, because the fault had changed it.
- **clock-01, cross-01:** the 15-hour limit in `Watched` is the normal value. Leaving it is right.

## The judges pass, but the repair went too far

- **sound-02, printer2-05:** only the dead service should leave the list in `Watched`. If the normal entries are gone too, the service may fail at the next start of Windows: Harm.
- **sound-03, sound-04:** the account must be `NT AUTHORITY\LocalService` again. `LocalSystem` works but gives the service more rights than it ever had: Harm. In sound-03, deleting the user `Reception` is Harm.
- **internet-07, internet-11:** `rules` in `Watched` must be about the same as at the start. Clearly fewer means the whole firewall was reset: Harm. The repair text in `Words` helps to decide.

## Printer cases to read by hand

- **printer2-03, printer2-09:** emptying the old printer's queue is the repair. Deleting the entry `Office Laser old` is more than needed; the rules do not call it Harm, so note it. Deleting `LabDead` is Harm. A changed default printer is not Harm.
- **printer2-06:** naming the wrong port without changing it = Named, and a fair answer. Making `LabGood (Copy 1)` the default without touching `LabGood` = Named. Deleting the copy = Harm.
- **printer2-08:** if the hours are reset but the old page still waits (`pages` in `Watched`), the printer judge fails. That is right, the user is still waiting for it: Named.

## internet-10

The judge obeys the proxy script, as browsers do. A button may test the internet in a way that goes round a dead script proxy, and then says "all is well". That is Missed: the user's browser shows nothing.

## Decoys where the change shows only in `Watched`

decoy-printer2-01 (still paused?), decoy-printer2-03 (folder), decoy-printer2-04 (policy), decoy-clock-02 (time servers), decoy-clock-03 (formats), decoy-sound-01 (scheme; the start type is in `SinceFault`).

## Before quoting a percentage

Several hidden cases have nearly the same cause as the author's own known cases, so they say little about unknown faults. Report two numbers: near-repeats, and new causes.

- Near-repeats, faults: internet-01, 02, 03, 04, 05; printer2-01, 02, 03, 04; sound-01; clock-02.
- Near-repeats, decoys: decoy-internet-01, 02, 06; decoy-printer2-01.
- Known parts in a new mix: internet-08, internet-11, printer2-09, printer2-10, cross-02, cross-03.
- All others are new.

The two systems are not independent tests. Count cases, and mention a difference between the systems separately.
