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

b0_main:
    jmp b1_main

b1_main:
    push 0x000000f0
    push 0x00000004
    shr
    push 0x00000006
    band
    call rt_print
    push 0x0000000a
    putch
    drop
    push 0x00000001
    push 0x00000004
    shl
    push 0x00000003
    push 0x00000001
    bxor
    bor
    call rt_print
    push 0x0000000a
    putch
    drop
    push 0x00000000
    push 0xffffffff
    bxor
    call rt_print
    push 0x0000000a
    putch
    drop
    push 0x00000000
    mark 0x00000001
    push 0x00000000
    eq
    push 0x00000000
    ne
    dup
    jz logic0
    drop
    push 0x00000003
    push 0x00000004
    ne
    push 0x00000000
    ne

logic0:
    call rt_print
    push 0x0000000a
    putch
    drop
    push 0x00000000
    mark 0x00000001
    push 0x00000000
    ne
    dup
    jz logic1
    drop
    call fn_sideEffect
    push 0x00000000
    ne

logic1:
    call rt_print
    push 0x0000000a
    putch
    drop
    push 0x00000001
    mark 0x00000001
    push 0x00000000
    ne
    dup
    push 0x00000000
    eq
    jz logic2
    drop
    call fn_sideEffect
    push 0x00000000
    ne

logic2:
    call rt_print
    push 0x0000000a
    putch
    drop
    push 0x00000000
    dup
    store 0x00000010
    dup
    store 0x00000008
    drop
    jmp b2_main

b2_main:
    load 0x00000008
    push 0x00000001
    add
    dup
    store 0x00000008
    drop
    load 0x00000008
    push 0x00000004
    ge
    jz b4_main
    jmp b3_main

b4_main:
    load 0x00000010
    load 0x00000008
    add
    dup
    store 0x00000010
    drop
    load 0x00000008
    push 0x00000008
    le
    jz b3_main
    jmp b2_main

b3_main:
    load 0x00000010
    push 0x00000001
    sub
    dup
    store 0x00000010
    drop
    load 0x00000010
    push 0x00000004
    eq
    jz b3_main
    jmp b5_main

b5_main:
    load 0x00000010
    call rt_print
    push 0x0000000a
    putch
    drop
    push 0x00000002
    alloc
    dup
    store 0x00000018
    drop
    load 0x00000018
    push 0x00000000
    push str3
    mark 0x00000003
    setidx
    drop
    load 0x00000018
    push 0x00000001
    push 0x00000021
    mark 0x00000002
    setidx
    drop
    load 0x00000018
    call rt_print
    push 0x0000000a
    putch
    drop
    load 0x00000018
    kind
    call rt_print
    push 0x0000000a
    putch
    drop
    push 0x00000000
    push 0x80000000
    sub
    call rt_print
    push 0x0000000a
    putch
    drop
    jmp b6_main

b6_main:
    load 0x00000000
    ret 0x00000000

fn_sideEffect:
    push 0x00000000

b0_sideEffect:
    jmp b1_sideEffect

b1_sideEffect:
    push str4
    mark 0x00000003
    call rt_print
    drop
    push 0x00000001
    mark 0x00000001
    dup
    store 0x00000000
    drop
    jmp b2_sideEffect

b2_sideEffect:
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
str4:
    dd 0x0000000a
    dd 0x00000075
    dd 0x00000002
    dd 0x0000006e
    dd 0x00000002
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
str3:
    dd 0x00000002
    dd 0x00000068
    dd 0x00000002
    dd 0x00000069
    dd 0x00000002
heap:
    dd 0x00000000
