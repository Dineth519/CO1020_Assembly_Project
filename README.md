# CO1020 ARM Assembly Shell Project

**Department of Computer Engineering, University of Peradeniya**  
**Course:** CO1020 - Computer Systems Programming  
**Group:** 65  

This project is a **simple command-line shell** implemented in **ARM Assembly**. It supports basic commands including printing messages, converting numbers to binary, computing powers of two, clearing the terminal, and exiting the shell.

---

## 📂 Files

- `shell.s` – Main ARM assembly source code file  
- `Project_Report.pdf` – Full project report detailing implementation, design decisions, and individual contributions  
- `README.md` – Project documentation  

---

## ⚙️ Supported CLI Commands

| Command | Description |
|---------|-------------|
| `help`  | Shows a list of all available commands |
| `hello` | Prints "Hello World!" on the screen |
| `clear` | Clears the terminal screen |
| `bin N` | Converts a positive decimal number `N` to binary. Ignored if `N` is not positive |
| `pow N` | Calculates `2^N` using bitwise shift. Valid for `0 ≤ N ≤ 31` |
| `exit`  | Exits the shell application |

> **Note:** All commands must be **lowercase**. Commands `bin` and `pow` require a numeric argument.

---

## 🖥️ How to Run on Ubuntu

### 1. Install ARM Cross-Compiler and QEMU Emulator

To build and run ARM assembly programs on Ubuntu, we need an ARM cross-compiler and an emulator. Open a terminal and run:

```bash
sudo apt update
sudo apt apt-get install gcc-arm-linux-gnueabi
sudo apt-get install qemu-user
```
### 2. Assemble and Link the Shell
```bash
# Compile the ARM assembly file
arm-linux-gnueabi-gcc -Wall shell.s -o shell

```

### 3. Run the Shell Using QEMU
```bash
qemu-arm -L /usr/arm-linux-gnueabi ./shell
```

---
## ⌨️ Example Shell Interaction (ASCII Diagram)

```text
+---------------------+
| shell> help         |
| Available commands: |
| hello               |
| help                |
| clear               |
| bin N               |
| pow N               |
| exit                |
+---------------------+
| shell> hello        |
| Hello World!        |
+---------------------+
| shell> bin 13       |
| 1101                |
+---------------------+
| shell> pow 5        |
| 32                  |
+---------------------+
| shell> clear        |
# Clears terminal     |
+---------------------+
| shell> exit         |
# Exits the shell     |
+---------------------+
```
---
## Authors

- **Sanjuna K.D.**    – [GitHub Profile](https://github.com/Dineth519)
- **Vishwaka A.G.S.** – [GitHub Profile](https://github.com/senath16)
---
