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
    call rt_read
    dup
    store 0x00000008
    drop
    jmp b2_main

b2_main:
    load 0x00000008
    push 0x00000000
    gt
    jz b7_main
    jmp b3_main

b3_main:
    call rt_read
    dup
    store 0x00000010
    drop
    getch
    dup
    store 0x00000018
    drop
    jmp b4_main

b4_main:
    load 0x00000018
    push 0x00000020
    mark 0x00000002
    eq
    jz b6_main
    jmp b5_main

b5_main:
    getch
    dup
    store 0x00000018
    drop
    jmp b4_main

b6_main:
    call rt_read
    dup
    store 0x00000020
    drop
    load 0x00000010
    load 0x00000018
    load 0x00000020
    call fn_calculate
    call rt_print
    push 0x0000000a
    putch
    drop
    load 0x00000008
    push 0x00000001
    sub
    dup
    store 0x00000008
    drop
    jmp b2_main

b7_main:
    load 0x00000000
    ret 0x00000000

fn_calculate:
    push 0x00000000

b0_calculate:
    jmp b1_calculate

b1_calculate:
    load 0xffffffe8
    push 0x0000002b
    mark 0x00000002
    eq
    jz b3_calculate
    jmp b2_calculate

b2_calculate:
    load 0xffffffe0
    load 0xfffffff0
    add
    dup
    store 0x00000000
    drop
    jmp b15_calculate

b3_calculate:
    load 0xffffffe8
    push 0x0000002d
    mark 0x00000002
    eq
    jz b5_calculate
    jmp b4_calculate

b4_calculate:
    load 0xffffffe0
    load 0xfffffff0
    sub
    dup
    store 0x00000000
    drop
    jmp b15_calculate

b5_calculate:
    load 0xffffffe8
    push 0x0000002a
    mark 0x00000002
    eq
    jz b7_calculate
    jmp b6_calculate

b6_calculate:
    load 0xffffffe0
    load 0xfffffff0
    mul
    dup
    store 0x00000000
    drop
    jmp b15_calculate

b7_calculate:
    load 0xffffffe8
    push 0x0000002f
    mark 0x00000002
    eq
    jz b9_calculate
    jmp b8_calculate

b9_calculate:
    load 0xffffffe8
    push 0x00000025
    mark 0x00000002
    eq
    jz b12_calculate
    jmp b8_calculate

b8_calculate:
    load 0xfffffff0
    push 0x00000000
    eq
    jz b11_calculate
    jmp b10_calculate

b10_calculate:
    push str0
    mark 0x00000003
    dup
    store 0x00000000
    drop
    jmp b15_calculate

b11_calculate:
    load 0xffffffe8
    push 0x0000002f
    mark 0x00000002
    eq
    jz b14_calculate
    jmp b13_calculate

b13_calculate:
    load 0xffffffe0
    load 0xfffffff0
    quot
    dup
    store 0x00000000
    drop
    jmp b15_calculate

b14_calculate:
    load 0xffffffe0
    load 0xfffffff0
    rem
    dup
    store 0x00000000
    drop
    jmp b15_calculate

b12_calculate:
    push str1
    mark 0x00000003
    dup
    store 0x00000000
    drop
    jmp b15_calculate

b15_calculate:
    load 0x00000000
    ret 0x00000018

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
str1:
    dd 0x00000010
    dd 0x00000075
    dd 0x00000002
    dd 0x0000006e
    dd 0x00000002
    dd 0x0000006b
    dd 0x00000002
    dd 0x0000006e
    dd 0x00000002
    dd 0x0000006f
    dd 0x00000002
    dd 0x00000077
    dd 0x00000002
    dd 0x0000006e
    dd 0x00000002
    dd 0x00000020
    dd 0x00000002
    dd 0x0000006f
    dd 0x00000002
    dd 0x00000070
    dd 0x00000002
    dd 0x00000065
    dd 0x00000002
    dd 0x00000072
    dd 0x00000002
    dd 0x00000061
    dd 0x00000002
    dd 0x00000074
    dd 0x00000002
    dd 0x0000006f
    dd 0x00000002
    dd 0x00000072
    dd 0x00000002
str0:
    dd 0x00000010
    dd 0x00000064
    dd 0x00000002
    dd 0x00000069
    dd 0x00000002
    dd 0x00000076
    dd 0x00000002
    dd 0x00000069
    dd 0x00000002
    dd 0x00000073
    dd 0x00000002
    dd 0x00000069
    dd 0x00000002
    dd 0x0000006f
    dd 0x00000002
    dd 0x0000006e
    dd 0x00000002
    dd 0x00000020
    dd 0x00000002
    dd 0x00000062
    dd 0x00000002
    dd 0x00000079
    dd 0x00000002
    dd 0x00000020
    dd 0x00000002
    dd 0x0000007a
    dd 0x00000002
    dd 0x00000065
    dd 0x00000002
    dd 0x00000072
    dd 0x00000002
    dd 0x0000006f
    dd 0x00000002
heap:
    dd 0x00000000
