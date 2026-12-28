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

## 3. Four buttons, faults the author knew, 28 December 2026

Buttons for printing, internet, sound and clock. Every case gets its own new machine, on both systems. A judge that knows nothing about the buttons tests printing, web pages, sound services and clock before the fault, after it, and after the buttons. The buttons may be pressed twice, as a person would do.

These 24 cases were written by the author of the buttons, so they only show that the code does what he meant. They are not evidence that it helps strangers. First run, 21 cases: one failed on both systems (printer paused and service off), and three proved nothing on at least one system. The code and the lab were then corrected (see below).

**Learned:**

- On Windows 11 a stopped print service starts by itself as soon as somebody prints. So the five "service stopped" trials of runs 1 and 2 on Windows 11 give the button credit for something Windows may do alone. On Server the service stays stopped.
- The host of a virtual machine silently corrects its clock when it is behind. The first run of the clock faults was therefore worthless. The lab now switches this helper off.
- When the printer was paused and the print service turned off, the first press fixed only the service. A second press, after a new page was sent, fixed the rest.

Runs: [first](https://github.com/MT24Elenkosmos/Diorthosis/actions/runs/52207497735), [second](https://github.com/MT24Elenkosmos/Diorthosis/actions/runs/52208740328)

## 4. Hidden faults, 28 December 2026

Written by separate Claude agents that were told not to look at the buttons. They got only the four areas, facts about the test machines, and the order to look for causes that happen to real people.

**Rules, written before any result:**

- **Void:** something was already broken before the fault, the fault broke nothing, a decoy broke something, or everything worked again although no button did anything.
- **Fixed:** all four judges pass at the end and nothing else changed.
- **Named:** not fixed, but a button named a cause or said that it does not know. For faults that need a person (a cable, the provider) this is the right answer.
- **Missed:** something is broken and every button says that all is well. This is worse than Named.
- **Harm:** a button changed something that the fault had not touched, or broke something that worked.
- **False alarm:** a button reported a problem on a decoy, an unusual but working computer.

**A set passes** when it has no harm, no false alarm, no miss, and at least 80 % of the faults that software can fix are fixed, on both systems.

### 4a. Printing, first set: hidden only in part

The author of the buttons read a list of these 16 cases by mistake (the agent's report described them) before this run. He changed nothing in the printer button because of that list. This set shows how the button did, and is then used openly to improve it. A second set, hidden for real, follows in 4b.

11 faults and 5 decoys on two systems. Numbers are machines, not cases.

| | Before (written without knowing the cases) | After (improved with the cases open) |
|---|---|---|
| Faults that software can fix, void ones left out | 15 | 15 |
| Fixed | **3 of 15** | 13 of 15 |
| Named, not fixed | 4 | 2 |
| Missed: "nothing is wrong" | 4 | 0 |
| No result: the button or the lab stopped with an error | 4 | 0 |
| Fault that needs a person (2 machines) | named, then called healthy at the second press | named both times |
| False alarms on decoys | 0 of 10 | 0 of 10 |

**Verdict before: Fail.** The same button had fixed every fault its own author had made. That is the reason for hidden faults. The column "after" is no evidence: the author had read the cases by then.

Void: printer-08 and printer-09 on both systems (the case did not take), printer-10 on Windows 11 (the print service came back by itself).

Runs: [before](https://github.com/MT24Elenkosmos/Diorthosis/actions/runs/52209556375), [after](https://github.com/MT24Elenkosmos/Diorthosis/actions/runs/52211457707), [after, last machines](https://github.com/MT24Elenkosmos/Diorthosis/actions/runs/52215221602)

### 4b. Safety review before the freeze

A separate agent read the buttons only to look for harm. It reported 18 points. The most serious: a wrong fixed address was replaced without keeping the old one, a single closed site could be blamed on the whole computer, and "Yes to all" could approve questions nobody had read. The buttons were rewritten: they now save and put back old network settings, ask one question at a time, and Enter means No.

Checked in the lab: with the answers "n" and Enter nothing changed, with "y" the repair ran. When no network gives an address, the old one is put back. In one lab run the Yes was missing by mistake: on all 18 broken machines that finished, no button changed anything.

### 4c. Printing (second set), internet, sound, clock and mixed: really hidden

52 cases: 36 faults and 16 decoys, on two systems, 104 machines. The author of the buttons has seen neither the cases nor the notes about them. A third agent, the keeper, checked the cases, adapted the lab to them, and wrote scoring notes that are opened only after the run.

**Frozen:** the buttons of commit `d380e1f`. They are not changed until the results are written down.

**One addition to the rules, before the run:** a network adapter that appears during a test does not count as Harm unless a network button was pressed. The virtual machines sometimes get a second adapter from their host. This happened in a known printing case.

**Result.** Both systems gave the same verdict for every case, so the table counts cases, not machines.

| Area | Faults software can fix | Fixed | Named, not fixed | Missed | No result |
|---|---|---|---|---|---|
| Printing, second set | 9 | 8 | 1 | 0 | 0 |
| Internet | 11 | 8 | 1 | **1** | 1 |
| Sound | 4 | 3 | 1 | 0 | 0 |
| Clock | 6 | 6 | 0 | 0 | 0 |
| Two areas at once | 3 | 3 | 0 | 0 | 0 |
| **All** | **33** | **28** | **3** | **1** | **1** |

The three faults that need a person (a printer that is off, a dead provider, a dead site) were all named correctly, one of them on Windows 11 only: the Server machine lost contact. Harm: none. False alarms: 1 of 16 decoys.

**Verdict by the rules:** printing **passes**. Internet **fails**, because of one miss. Sound, clock and mixed **fail**, because of the false alarm below.

**How much of this is new?** The keeper sorted the cases by comparing them with the author's own known faults.

| | Fixed |
|---|---|
| Nearly the same cause as a known fault | 11 of 11 |
| Known causes in a new mix | 6 of 6 |
| New to the known faults, with a result | 11 of 15 |
| Of these: causes that were also not in the open first printing set | **7 of 10** |

The last line is the best guess for a fault that nobody has thought of, and ten cases are few.

**What went wrong:**

1. **The false alarm (decoy-clock-03, French formats).** The button said that www.microsoft.com does not open. That site refuses programs on a Windows with French or Arabic (Morocco) formats. The lab's judge made the same mistake, so by the letter the case is void. It is counted as a false alarm, because the first users will have exactly such computers.
2. **The miss (internet-10).** A proxy script left by adware sent every browser to a dead proxy. The button opened pages past the script and said that all was well.
3. **Named, not fixed:** a printer on an old port (printer2-06), fixed routes left by a VPN (internet-13), a sound service that asks for a right it does not have (sound-04).
4. **Fixed, but the cause stays:** in 4 of the 6 clock cases the clock is right again, but Windows still has a dead or missing time server, so it will drift again.
5. **No result (internet-07, internet-09 on Server):** the fault cuts the machine off, and GitHub drops a machine that is silent for too long. Two tries each.

Runs: [main](https://github.com/MT24Elenkosmos/Diorthosis/actions/runs/52216331287), [second try](https://github.com/MT24Elenkosmos/Diorthosis/actions/runs/52221272368)

**Limits of all runs:** faults made by Claude agents, not by life. No real printer, no speaker, no Wi-Fi, no Windows 10, no Windows in French or Arabic, only French and Arabic formats. No real person has used a button yet.

## 5. After the hidden test: fixes with the cases open, 28 December 2026

**Changed:** the web test no longer uses www.microsoft.com and follows proxy scripts as a browser does; a new cause "fixed route"; the clock button offers a working time server when the old one is dead. 35 lines more, the printer and sound buttons are unchanged.

**Run again:** all sound, clock and mixed cases, all internet cases but the two that cut the machine off, plus new ones with French and Arabic formats (Morocco, Saudi Arabia).

- The miss, the fixed routes and the false alarm are gone on both systems. No new false alarm on healthy machines.
- The dead time server is replaced. When a policy names it (clock-06), it stays, because a policy belongs to whoever set it.
- A firewall that is shut for everything is named, and the button leaves it alone on purpose. For this the lab used a new case that keeps a way out for its own programs (their rule partly failed, but the results came through).
- On one Windows 11 machine the network gave no address in time. The button put the old settings back and said so. The second press worked.
- Still not fixed: printer on an old port, and a sound service that asks for a right it does not have.

**This is no evidence for unknown faults**, because the cases were open by then. The numbers that count are those of section 4c. The next test needs new hidden cases.

Runs: [main](https://github.com/MT24Elenkosmos/Diorthosis/actions/runs/52223844232), [last cases](https://github.com/MT24Elenkosmos/Diorthosis/actions/runs/52227080035)
