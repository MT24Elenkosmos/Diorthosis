# Keeper's log

**Not for the author of the buttons before his code is frozen.** The same holds for `scoring-notes.md`, `hidden/` and a comparison of the changed lab files with the old ones.

52 cases ready (internet 19, mixed 18, printer2 15), 0 rejected. Each runs on two systems, so 104 machines. Nothing was run: there is no Windows and no PowerShell here. All files were read by eye, and a small script checked brackets, quotes, header lines, ASCII and forbidden commands.

Only the three folders named in the task were used. `/home/claude/heldout/printer` was not opened, apart from its file names.

## Changes to the lab

| File | Change | Why |
|---|---|---|
| run-case.ps1 | Two optional header lines in a case: `Watch` (one more thing to look at; result in the new field `Watched`) and `Undo` (its own way back) | Keeps every case-specific detail out of the lab files, which the author can see |
| run-case.ps1 | The clock is put back from a stopwatch, before the network | The old way asked a time server. That can fail with the 15-hour limit of clock-01 and cross-01, and in 2021 no result can leave the machine |
| run-case.ps1 | Break, press and judge sit in `try`; the clean-up no longer stops at an error; it waits up to about two minutes for GitHub | One error on a cut-off machine lost the result |
| run-case.ps1 | No second press if the machine is cut off from GitHub and the next round would pass about ten minutes; said in the new field `Stopped` | As far as I know, GitHub gives up a silent machine after about ten minutes. Mostly concerns internet-09, and other cut-off cases only when the first press fails and is slow |
| run-case.ps1 | The time provider of the virtual machine's host is switched off, next to the existing line that stops its service | Several clock cases leave Windows Time running, and the host could repair the clock without a button |
| run-case.ps1 | New fields `SinceFault` (all differences from the broken machine) and `Words` (the full last line of each button) | `ExtraChanges` stays empty when a button undoes a decoy. Some verdicts need the button's own words |
| run-case.ps1 | Ends with `exit 0` | A failed time sync in the clean-up turned a good result red |
| judge.ps1 | A site is opened through exactly the proxy that Windows names for it | From memory of .NET: with a proxy script it goes round a dead proxy and connects directly. Browsers do not. internet-10 would have been judged as working |
| state.ps1 | Firewall "NotConfigured" is written as "Allow" | Both mean the same. A correct repair of internet-07 would have looked like an extra change |
| run-case.ps1 | Every fresh process has a time limit and is ended with its children: print test 90 s, other judges 180 s, state 180 s, watch 60 s, case 5 min, check 5 min, repair 8 min. New field `Timeouts` | Asked for by the author after some Windows 11 machines hung |
| run-case.ps1 | Limits shrink when the job runs short of time (never below 45 s), and there is no second press if it could not finish by minute 17 | The machine must be put back before the 25-minute limit |
| run-case.ps1 | One log line per step with the seconds since the start | Shows where a machine hangs |
| judge.ps1 | Can judge the named areas only | The print test needs a process of its own |

What can hang when the print service cannot start (found by reading, not measured): `Out-Printer` and the `Win32_PrintJob` query in the judge, `Get-Printer` in a Watch line, a page test inside a case, and any button that asks Windows about printers. None of them had a time limit. The old way of reading output also waited for every child process that kept the output open. Output now goes to files, so that can no longer happen.

lab.yml is unchanged. Judges, buttons and cases all run as the same user, so nothing was needed there.

## Changes to case files

- internet-10: its helper now runs 40 minutes, not 20. It would otherwise remove the fault by itself during a slow run.
- decoy-internet-05: throws if it has to switch the adapter on again, so that a decoy that is not in place can be seen.
- internet-09: `Undo` line.
- `Watch` line in 34 files. It only reads.

## Doubts that remain

- internet-13: if the first way to set the route is refused, the second may do nothing on Azure. Then the case is void.
- internet-12: if example.com answers from an address outside the ranges found, the case is void.
- clock-02 and clock-05 put the clock forward. If the runner loses contact once in that time, it may drop the job. Run that case again.
- The changed lab should first run the author's own cases once, because the changes are untested.
