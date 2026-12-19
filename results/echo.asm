[section code]

start:
    boot heap
    call fn_main
    drop
    hlt

fn_main:
    push 0x00000000
    push 0x00000000
    push 0x00000000
    push 0x00000000
    push 0x00000000

b0_main:
    jmp b1_main

b1_main:
    push 0x00000050
    dup
    store 0x00000020
    drop
    load 0x00000020
    alloc
    dup
    store 0x00000008
    drop
    push 0x00000000
    dup
    store 0x00000010
    drop
    jmp b2_main

b2_main:
    load 0x00000010
    load 0x00000020
    lt
    jz b4_main
    jmp b3_main

b3_main:
    getch
    dup
    store 0x00000018
    drop
    load 0x00000018
    push 0x0000000a
    eq
    jz b5_main
    jmp b4_main

b5_main:
    load 0x00000018
    push 0x0000000d
    eq
    jz b7_main
    jmp b4_main

b7_main:
    load 0x00000018
    push 0x00000000
    eq
    jz b10_main
    jmp b4_main

b10_main:
    load 0x00000008
    load 0x00000010
    load 0x00000018
    setidx
    drop
    load 0x00000010
    push 0x00000001
    add
    dup
    store 0x00000010
    drop
    jmp b2_main

b4_main:
    load 0x00000010
    call rt_print
    push 0x0000000a
    putch
    drop
    jmp b6_main

b6_main:
    load 0x00000010
    push 0x00000000
    gt
    jz b9_main
    jmp b8_main

b8_main:
    load 0x00000010
    push 0x00000001
    sub
    dup
    store 0x00000010
    drop
    load 0x00000008
    load 0x00000010
    index
    dup
    putch
    drop
    jmp b6_main

b9_main:
    push 0x0000000a
    dup
    putch
    drop
    jmp b11_main

b11_main:
    load 0x00000000
    ret 0x00000000

rt_print:
    load 0xfffffff0
    kind
    push 0x00000001
    eq
    jz rt_char
    load 0xfffffff0
    jz rt_false
    push 0x00000074
    putch
    push 0x00000072
    putch
    push 0x00000075
    putch
    push 0x00000065
    putch
    jmp rt_done

rt_false:
    push 0x00000066
    putch
    push 0x00000061
    putch
    push 0x0000006c
    putch
    push 0x00000073
    putch
    push 0x00000065
    putch
    jmp rt_done

rt_char:
    load 0xfffffff0
    kind
    push 0x00000002
    eq
    jz rt_sequence
    load 0xfffffff0
    putch
    jmp rt_done

rt_sequence:
    load 0xfffffff0
    kind
    push 0x00000003
    ge
    jz rt_int
    push 0x00000000

rt_loop:
    load 0x00000000
    load 0xfffffff0
    length
    lt
    jz rt_done
    load 0xfffffff0
    load 0x00000000
    index
    call rt_print
    drop
    load 0x00000000
    push 0x00000001
    add
    store 0x00000000
    jmp rt_loop

rt_int:
    load 0xfffffff0
    push 0x00000000
    lt
    jz rt_positive
    push 0x0000002d
    putch
    load 0xfffffff0
    jmp rt_number

rt_positive:
    push 0x00000000
    load 0xfffffff0
    sub

rt_number:
    call rt_digits
    drop

rt_done:
    push 0x00000000
    ret 0x00000008

rt_digits:
    load 0xfffffff0
    push 0xfffffff6
    le
    jz rt_unit
    load 0xfffffff0
    push 0x0000000a
    quot
    call rt_digits
    drop

rt_unit:
    push 0x00000030
    load 0xfffffff0
    push 0x0000000a
    rem
    sub
    putch
    push 0x00000000
    ret 0x00000008

[section ram]
heap:
    dd 0x00000000
