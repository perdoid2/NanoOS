[BITS 16]
[ORG 0x7C00]

start:
    ; Настройка сегментов и стека
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    ; Загрузка 2-го сектора диска (где лежит ядро с командами) в память 0x7E00
    mov ah, 0x02        ; Функция чтения секторов BIOS
    mov al, 3           ; Читаем 3 сектора (1536 байт)
    mov ch, 0           ; Цилиндр 0
    mov cl, 2           ; Сектор 2 (сектор 1 - это сам загрузчик)
    mov dh, 0           ; Головка 0
    mov bx, 0x7E00      ; Адрес в ОЗУ, куда грузим ядро
    int 0x13

    jmp 0x0000:kernel_entry ; Прыгаем в ядро!

; Сигнатура загрузочного сектора (ровно 512 байт)
times 510 - ($ - $$) db 0
dw 0xAA55

; ==========================================
; ДАЛЬШЕ ИДЁТ ЯДРО NANOOS (Сектора 2-4)
; ==========================================
kernel_entry:
    call clear_screen

    mov si, banner
    call print_string

main_loop:
    mov si, prompt
    call print_string

    mov di, cmd_buffer
    call read_line

    ; Проверка пустой строки
    mov al, [cmd_buffer]
    cmp al, 0
    je main_loop

    ; Сравнение с командой "help"
    mov si, cmd_buffer
    mov di, cmd_help
    call strcmp
    jc do_help

    ; Сравнение с командой "info"
    mov si, cmd_buffer
    mov di, cmd_info
    call strcmp
    jc do_info

    ; Сравнение с командой "cls"
    mov si, cmd_buffer
    mov di, cmd_cls
    call strcmp
    jc do_cls

    ; Сравнение с командой "reboot"
    mov si, cmd_buffer
    mov di, cmd_reboot
    call strcmp
    jc do_reboot

    ; Неизвестная команда
    mov si, msg_unknown
    call print_string
    jmp main_loop

do_help:
    mov si, msg_help
    call print_string
    jmp main_loop

do_info:
    mov si, msg_info
    call print_string
    jmp main_loop

do_cls:
    call clear_screen
    jmp main_loop

do_reboot:
    jmp 0xFFFF:0x0000     ; Аппаратная перезагрузка CPU

; --- ФУНКЦИИ ---
clear_screen:
    mov ax, 0x0003        ; Текстовый режим 80x25 (очищает экран)
    int 0x10
    ; Меняем цвет на зелёный на чёрном (хакерский вайб)
    mov ah, 0x0B
    mov bh, 0x00
    mov bl, 0x00
    int 0x10
    ret

print_string:
    lodsb
    or al, al
    jz .done
    mov ah, 0x0E
    mov bl, 0x0A          ; Светло-зелёный текст
    int 0x10
    jmp print_string
.done:
    ret

read_line:
    xor cx, cx
.loop:
    xor ah, ah
    int 0x16              ; Ждём нажатия клавиши
    cmp al, 0x0D          ; Enter?
    je .done
    cmp al, 0x08          ; Backspace?
    je .backspace
    cmp cx, 31            ; Макс. длина команды 31 символ
    jae .loop

    stosb                 ; Сохраняем символ в буфер
    inc cx
    mov ah, 0x0E          ; Выводим символ на экран
    int 0x10
    jmp .loop

.backspace:
    test cx, cx
    jz .loop
    dec di
    dec cx
    mov ah, 0x0E
    mov al, 0x08
    int 0x10
    mov al, ' '
    int 0x10
    mov al, 0x08
    int 0x10
    jmp .loop

.done:
    mov al, 0
    stosb
    mov si, newline
    call print_string
    ret

strcmp:
.loop:
    mov al, [si]
    mov bl, [di]
    cmp al, bl
    jne .not_equal
    test al, al
    jz .equal
    inc si
    inc di
    jmp .loop
.not_equal:
    clc
    ret
.equal:
    stc
    ret

; --- ДАННЫЕ И СТРОКИ ---
banner      db '========================================', 13, 10
            db '  NanoOS v0.1 [Real-Mode Kernel]        ', 13, 10
            db '  Size: 2 KB | RAM: 640 KB Base         ', 13, 10
            db '========================================', 13, 10
            db 'Type "help" for commands.', 13, 10, 13, 10, 0

prompt      db 'NanoOS> ', 0
newline     db 13, 10, 0

cmd_help    db 'help', 0
cmd_info    db 'info', 0
cmd_cls     db 'cls', 0
cmd_reboot  db 'reboot', 0

msg_help    db 'Commands: help, info, cls, reboot', 13, 10, 0
msg_info    db 'NanoOS Kernel v0.1 | 16-bit x86 | Built from scratch!', 13, 10, 0
msg_unknown db 'Unknown command. Type "help".', 13, 10, 0

cmd_buffer  times 32 db 0

; Добиваем образ до 2048 байт (4 сектора по 512 байт)
times 2048 - ($ - $$) db 0