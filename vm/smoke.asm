[section code]
    boot heap
    push 60
    push 5
    add
    putch
    push msg
    push 0
    index
    putch
    getch
    putch
    hlt
[section ram]
msg:
    dd 1, 66, 2
heap:
    dd 0
