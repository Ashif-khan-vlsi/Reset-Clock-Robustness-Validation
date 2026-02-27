# Reset-Clock-Robustness-Validation
# – Synchronous FIFO

## 1️⃣ Objective
Design and validate a synchronous FIFO focusing on:
- Reset correctness in all scenarios
- Clean clock-edge behavior
- No unintended state retention
- No glitch-induced incorrect output
- Safe reset de-assertion
- Recovery from unknown (X) states

---

## 2️⃣ Design Description
- 8-depth FIFO
- 8-bit data width
- Single clock domain
- Synchronous active-high reset
- Full and Empty flags

Pointer-based architecture:
- `wr_ptr`
- `rd_ptr`
- `count`

---

## 3️⃣ Reset Strategy
- Fully synchronous reset
- All sequential elements reset:
  - `wr_ptr`
  - `rd_ptr`
  - `count`
  - `data_out`
  - `full`
  - `empty`

Power-on expected state:
- `empty = 1`
- `full = 0`
- `data_out = 0`
- pointers = 0

---

## 4️⃣ Clock Strategy
- All state changes on `posedge clk`
- No combinational feedback in control path
- Clock stop/restart tested using `clk_en`
- Verified no state change when clock halted

---

## 5️⃣ Test Scenarios Executed

✔ Clean Reset at Time 0  
✔ Reset During Operation  
✔ Reset De-assertion Near Clock Edge  
✔ Intentional Reset Bug Injection  
✔ Clock Stop Test  
✔ Random Stress Testing  
✔ X-Propagation Test  

---

## 6️⃣ Assertions Added
- FIFO must be empty during reset
- No write allowed when full
- No read allowed when empty

Assertions detected:
- Reset timing artifact
- Invalid read attempts

---

## 7️⃣ Bug Identified
Reset de-assertion bug due to missing `rd_ptr` initialization.

Impact:
- Data corruption
- Unknown propagation

Fix:
- Proper reset of all sequential registers

---

## 8️⃣ Key Learnings
- Synchronous reset updates only on clock edge
- All state elements must be reset
- Unknown states propagate aggressively
- Clock gating must not alter state
- Assertions strengthen validation
- Waveform debugging is critical
