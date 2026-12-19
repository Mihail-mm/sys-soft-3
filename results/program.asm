[section code]

start:
    boot heap
    call fn_main
    drop
    hlt

fn_report:
    push 0x00000000

b0_report:
    jmp b1_report

b1_report:
    load 0xffffffe8
    call rt_print
    drop
    load 0xfffffff0
    call rt_print
    push 0x0000000a
    putch
    drop
    jmp b2_report

b2_report:
    load 0x00000000
    ret 0x00000010

fn_factorial:
    push 0x00000000

b0_factorial:
    jmp b1_factorial

b1_factorial:
    load 0xfffffff0
    push 0x00000001
    le
    jz b3_factorial
    jmp b2_factorial

b2_factorial:
    push 0x00000001
    dup
    store 0x00000000
    drop
    jmp b4_factorial

b3_factorial:
    load 0xfffffff0
    load 0xfffffff0
    push 0x00000001
    sub
    call fn_factorial
    mul
    dup
    store 0x00000000
    drop
    jmp b4_factorial

b4_factorial:
    load 0x00000000
    ret 0x00000008

fn_gcd:
    push 0x00000000

b0_gcd:
    jmp b1_gcd

b1_gcd:
    load 0xfffffff0
    push 0x00000000
    eq
    jz b3_gcd
    jmp b2_gcd

b2_gcd:
    load 0xffffffe8
    dup
    store 0x00000000
    drop
    jmp b4_gcd

b3_gcd:
    load 0xfffffff0
    load 0xffffffe8
    load 0xfffffff0
    rem
    call fn_gcd
    dup
    store 0x00000000
    drop
    jmp b4_gcd

b4_gcd:
    load 0x00000000
    ret 0x00000010

fn_main:
    push 0x00000000
    push 0x00000000
    push 0x00000000
    push 0x00000000
    push 0x00000000

b0_main:
    jmp b1_main

b1_main:
    push 0x00000004
    alloc
    dup
    store 0x00000008
    drop
    load 0x00000008
    push 0x00000000
    push 0x0000000c
    setidx
    drop
    load 0x00000008
    push 0x00000001
    push 0x00000012
    setidx
    drop
    load 0x00000008
    push 0x00000002
    push 0x0000001e
    setidx
    drop
    load 0x00000008
    push 0x00000003
    push 0x00000000
    setidx
    drop
    push 0x00000000
    dup
    store 0x00000018
    dup
    store 0x00000010
    drop
    jmp b2_main

b2_main:
    load 0x00000010
    load 0x00000008
    length
    lt
    jz b4_main
    jmp b3_main

b3_main:
    load 0x00000008
    load 0x00000010
    index
    push 0x00000000
    gt
    jz b4_main
    jmp b5_main

b5_main:
    load 0x00000018
    load 0x00000008
    load 0x00000010
    index
    push 0x0000000c
    call fn_gcd
    add
    dup
    store 0x00000018
    drop
    load 0x00000010
    push 0x00000001
    add
    dup
    store 0x00000010
    drop
    jmp b2_main

b4_main:
    push str0
    mark 0x00000003
    load 0x00000018
    call fn_report
    drop
    push str1
    mark 0x00000003
    push 0x00000005
    call fn_factorial
    call fn_report
    drop
    push 0x0000002a
    dup
    store 0x00000020
    drop
    load 0x00000020
    call rt_print
    push 0x0000000a
    putch
    drop
    push str2
    mark 0x00000003
    dup
    store 0x00000020
    drop
    load 0x00000020
    call rt_print
    push 0x0000000a
    putch
    drop
    load 0x00000018
    push 0x00000018
    eq
    dup
    store 0x00000020
    drop
    load 0x00000020
    call rt_print
    push 0x0000000a
    putch
    drop
    push 0x00000058
    mark 0x00000002
    dup
    store 0x00000020
    drop
    load 0x00000020
    call rt_print
    push 0x0000000a
    putch
    drop
    jmp b6_main

b6_main:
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
str2:
    dd 0x00000005
    dd 0x00000073
    dd 0x00000002
    dd 0x00000074
    dd 0x00000002
    dd 0x00000061
    dd 0x00000002
    dd 0x00000063
    dd 0x00000002
    dd 0x0000006b
    dd 0x00000002
str1:
    dd 0x00000005
    dd 0x00000066
    dd 0x00000002
    dd 0x00000061
    dd 0x00000002
    dd 0x00000063
    dd 0x00000002
    dd 0x00000074
    dd 0x00000002
    dd 0x0000003d
    dd 0x00000002
str0:
    dd 0x00000004
    dd 0x00000073
    dd 0x00000002
    dd 0x00000075
    dd 0x00000002
    dd 0x0000006d
    dd 0x00000002
    dd 0x0000003d
    dd 0x00000002
heap:
    dd 0x00000000
