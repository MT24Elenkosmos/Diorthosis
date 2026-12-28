# Lab results

Every run is written down, passed or failed.

## 1. Printer button, 28 December 2026

**Rule, written before the run:** 15 of 15 faults fixed, 5 of 5 healthy machines left alone, nothing else changed in Windows.

| Machine | Faults fixed | Healthy left alone | Verdict |
|---|---|---|---|
| Windows 11 Enterprise 25H2 (arm64) | 15 of 15 | 5 of 5 | **Pass** |
| Windows Server 2025 (x64) | 14 of 15 | 5 of 5 | **Fail** |

**The failure (Server, trial 4):** the button fixed printing, but the start type of the BITS service went from automatic to manual during the trial. The button never touches BITS. A control machine with no fault and no button showed the same change, made by the Windows system account. So Windows is the likely cause, but by the rule above the run still counts as failed.

**Learned before the button was written:** in three ways of getting a page stuck, Windows printed or dropped the page by itself once the printer was back. So the button first says "turn the printer on", and deletes a waiting page only after a yes.

**Consent:** answering No changed nothing. Answering Yes started the service.

**Limits:** three known faults, made by the same author as the button. No real printer, no real user, no 64-bit Intel or AMD copy of Windows 11.

Runs: [lab](https://github.com/MT24Elenkosmos/Diorthosis/actions/runs/52201808136), [controls](https://github.com/MT24Elenkosmos/Diorthosis/actions/runs/52203732833)

## 2. Printer button again, 28 December 2026

**Rule, written before the run:** the same as run 1, except that a change to the start type of BITS no longer counts. Mohammed Tahri approved this change after seeing run 1 and its control machine. Run 1 stays recorded as a fail.

| Machine | Faults fixed | Healthy left alone | Verdict |
|---|---|---|---|
| Windows 11 Enterprise 25H2 (arm64) | 13 of 15 | 5 of 5 | **Fail** |
| Windows Server 2025 (x64) | 15 of 15 | 5 of 5 | **Pass** |

**The failure (Windows 11, trials 3 and 4):** printing was fixed both times, but the start type of the IsolationSession service went from manual to automatic in one trial and back in the next. The button never touches it. Windows probably did this by itself, but nothing in this run proves it, and the rule excused only BITS.

**What changed because of it:** adding one service after another to a list of excuses is a bad rule. From run 3 on, the Windows event log decides: a changed start type counts when a person or a program made the change, and does not count when the Windows system account made it.

Run: [lab](https://github.com/MT24Elenkosmos/Diorthosis/actions/runs/52206173995)
