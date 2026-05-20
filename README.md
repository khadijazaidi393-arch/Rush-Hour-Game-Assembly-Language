# Rush Hour 🚖

A console-based taxi simulator game written in x86 Assembly Language using the Irvine32 library. This project was developed as part of the Computer Organization and Assembly Language (COAL) course.

## 🎮 Gameplay

In **Rush Hour**, you play as a taxi driver navigating through a grid-based city. Your goal is to pick up passengers and packages, and successfully drop them off to earn points while avoiding obstacles along the way!

### Features
- **Two Game Modes:**
  - **Time Mode:** Race against the clock to get the highest score possible.
  - **Endless Mode:** Play at your own pace without time limits.
- **Choose Your Taxi:**
  - **Red Taxi:** Less penalty for hitting obstacles (-2 points).
  - **Yellow Taxi:** Higher penalty for hitting obstacles (-3 points).
- **Leaderboard:** Tracks the top 10 highest scores!
- **Stats Tracking:** Monitors your score, remaining time, passengers picked up, and packages delivered.
- **Save & Continue:** Pause and continue your game.

## 🕹️ Controls
- **W / A / S / D**: Move your taxi (Up, Left, Down, Right)
- **SPACE**: Pick up and Drop off passengers/packages
- **P**: Pause Game
- **R**: Reset Screen
- **M**: Return to Menu (from Game Over/Leaderboard/Instructions)

## 🎯 Scoring System
- **+10 Points:** Successfully dropping off a passenger or package.
- **-2 Points:** Colliding with an obstacle (Red Taxi).
- **-3 Points:** Colliding with an obstacle (Yellow Taxi).

## 🛠️ Requirements & Setup

To run and compile this game, you will need:
- **Visual Studio** (with C++ Desktop Development tools)
- **MASM** (Microsoft Macro Assembler)
- **Irvine32 Library**

### How to Run
1. Open `project.sln` in Visual Studio.
2. Ensure the Irvine32 library paths are correctly configured in the project properties.
3. Build the solution and run the program (`Ctrl + F5`).

## 📁 Project Structure
- `i246506_DS-B_Khadija_CoalProject.asm`: Main Assembly source code containing the game logic.
- `leaderboard.dat`: Data file used to store the top 10 high scores.
- `project.sln` / `project.vcxproj`: Visual Studio solution and project configuration files.
- `i246506_DS-B_Khadija_CoalProject.docx`: Project documentation/report.
- `i246506_DS-B_Khadija_CoalProject.mp4`: Video demonstration of the game.

---
*Developed by Khadija (i246506, DS-B) for the COAL Lab Project.*
