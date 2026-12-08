# Prompts

## 1. The request (the one used in the videos)
Give the AI the spec file and this message. Change `PROJECT` to your folder.

```
Make a fireball in my Godot project. Follow the spec in FIREBALL_SPEC.md, in the project folder.

Project folder: PROJECT
Work only inside that folder and don't read other folders of the disk. `godot` (4.6) is on the PATH; run games
headless or close any window you open. When you're done, tell me what you made, what you checked and how long/how
many attempts it took, including anything that failed on the way.
```
For the dome, swap "a fireball" for "a fire dome" and the file name for FIRE_DOME_SPEC.md.

## 2. Keep the tests hidden
Do **not** put `tests/judge_*.gd` in the folder while the AI works. Copy them in only after it says it is done.
An AI that can read the test can write code that passes the test and nothing else.

## 3. When it fails
Paste the FAIL lines back, nothing else:
```
My hidden test says:
[JUDGE] speed 120 hits once: FAIL 33/34 ok
Find the cause, fix it, and prove the fix with your own headless test. Do not ask to see my test.
```

## 4. Your own rule, in spec form
Each rule must be something a script can check: a number, a count, a yes/no. "Feels good" is not a rule;
"the target loses exactly 40, once" is.
