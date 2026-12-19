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

b0_main:
    jmp b1_main

b1_main:
    call rt_read
    dup
    store 0x00000008
    drop
    load 0x00000008
    push 0x00000000
    lt
    jz b3_main
    jmp b2_main

b3_main:
    load 0x00000008
    push 0x0000000c
    gt
    jz b4_main
    jmp b2_main

b2_main:
    push str0
    mark 0x00000003
    call rt_print
    push 0x0000000a
    putch
    drop
    jmp b7_main

b4_main:
    push 0x00000000
    dup
    store 0x00000010
    drop
    jmp b5_main

b5_main:
    load 0x00000010
    load 0x00000008
    le
    jz b7_main
    jmp b6_main

b6_main:
    load 0x00000010
    call fn_fib
    call rt_print
    push 0x0000000a
    putch
    drop
    load 0x00000010
    push 0x00000001
    add
    dup
    store 0x00000010
    drop
    jmp b5_main

b7_main:
    load 0x00000000
    ret 0x00000000

fn_fib:
    push 0x00000000

b0_fib:
    jmp b1_fib

b1_fib:
    load 0xfffffff0
    push 0x00000002
    lt
    jz b3_fib
    jmp b2_fib

b2_fib:
    load 0xfffffff0
    dup
    store 0x00000000
    drop
    jmp b4_fib

b3_fib:
    load 0xfffffff0
    push 0x00000001
    sub
    call fn_fib
    load 0xfffffff0
    push 0x00000002
    sub
    call fn_fib
    add
    dup
    store 0x00000000
    drop
    jmp b4_fib

b4_fib:
    load 0x00000000
    ret 0x00000008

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

rt_read:
    push 0x00000000
    push 0x00000001

rt_skip:
    getch
    dup
    push 0x00000020
    gt
    jz rt_space
    jmp rt_sign

rt_space:
    jz rt_end
    jmp rt_skip

rt_sign:
    dup
    push 0x0000002d
    eq
    jz rt_next
    drop
    push 0xffffffff
    store 0x00000008

rt_byte:
    getch

rt_next:
    dup
    push 0x00000030
    ge
    jz rt_delimiter
    dup
    push 0x00000039
    le
    jz rt_delimiter
    push 0x00000030
    sub
    load 0x00000000
    push 0x0000000a
    mul
    add
    store 0x00000000
    jmp rt_byte

rt_delimiter:
    drop

rt_end:
    mul
    ret 0x00000000

[section ram]
str0:
    dd 0x0000000e
    dd 0x00000065
    dd 0x00000002
    dd 0x00000078
    dd 0x00000002
    dd 0x00000070
    dd 0x00000002
    dd 0x00000065
    dd 0x00000002
    dd 0x00000063
    dd 0x00000002
    dd 0x00000074
    dd 0x00000002
    dd 0x00000065
    dd 0x00000002
    dd 0x00000064
    dd 0x00000002
    dd 0x00000020
    dd 0x00000002
    dd 0x00000030
    dd 0x00000002
    dd 0x0000002e
    dd 0x00000002
    dd 0x0000002e
    dd 0x00000002
    dd 0x00000031
    dd 0x00000002
    dd 0x00000032
    dd 0x00000002
heap:
    dd 0x00000000
