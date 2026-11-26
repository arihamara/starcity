bits 16
org 100h

    mov ax, 13h         ; 320×200, 256 colors
    int 10h

    mov ax, 0A000h
    mov es, ax          ; ES = video memory
    cld
    mov si, 7              ; advance to entry 0 for the first note

.frame:
    dec byte [noteTimer]   ; once per frame, not once per retrace poll
    jnz .draw_frame
    mov byte [noteTimer], 0xFF
    call .note_off         ; release the current note before advancing
    inc si
    and si, 7              ; cycle through houseHeight[0..7]

    mov ax, 0x6490         ; AH = velocity 100, AL = Note On
    call .send_note

.draw_frame:
    push si                ; preserve the note index while drawing
    mov dx, 3DAh           ; restore VGA status port after MIDI
    xor di, di

    mov al, 0xf+4          ; color blue
    mov cx, 320*120     ; sky
    rep stosb

    mov ax, 1               ; fixed seed keeps stars in place
    xor di, di              ; restart at the first sky pixel
.sky_pixel:
    imul ax, ax, 25173
    add ax, 13849
    test ah, ah
    jnz .next_sky_pixel
    mov byte [es:di], 0x15    ; white star
.next_sky_pixel:
    inc di
    cmp di, 320 * 120
    jb .sky_pixel

    mov si, 7               ; draw height entries 7 through 1
    mov bp, 60              ; house X before the first step
.draw_house:
    add bp, 20
    movzx bx, byte [houseHeight + si]
    mov di, 120
    sub di, bx              ; top Y = ground Y - height
    imul di, di, 320
    add di, bp

    mov ax, 0x1D19          ; alternate wall colors 0x19 and 0x1D
.house_wall:
    mov cl, 15             ; CH is zero after the preceding REP fill
    rep stosb              ; fill the whole row with AL
    add di, 320 - 15
    xchg al, ah            ; switch colors for the next row
    dec bx
    jnz .house_wall

    dec si
    jnz .draw_house

    ; Copy the water reflection.
    push ds
    push es
    pop ds

    mov si, 119 * 320       ; first source row: just above the water
    mov di, 120 * 320 - 2      ; first destination row: water surface
    mov bl, 80              ; rows 120 through 199; BX is zero after the walls
.reflect_row:

    mov ax, word[cs:frameIndex]
    shr ax, 3
    add ax, bx
    and ax, 1
    add ax, bx
    sub ax, 80
    inc ax                  ; BX starts at 80: offset is 1, 2, 1, 2
    add di, ax

    mov cx, 320
    sub cx, ax              ; copy only what fits on this row
    rep movsb
    add si, ax              ; account for the source bytes we didn't copy
    sub si, 2 * 320         ; go to the previous source row
    dec bx
    jnz .reflect_row
    pop ds

    mov bx, 120 * 320
    mov cx, 80 * 320
.fade:

    sub byte [es:bx], 3
    inc bx
    loop .fade

.wait_end:
    inc word[frameIndex]
    in al, dx
    test al, 8
    jnz .wait_end

.wait_start:
    in al, dx
    test al, 8
    jz .wait_start



    pop si                 ; restore the current note index
    ; Check keyboard without waiting.
    mov ah, 1
    int 16h
    jz .frame           ; no key: next frame

    xor ah, ah
    int 16h             ; read pressed key
    cmp al, 27          ; Escape?
    jne .frame

    call .note_off

    mov ax, 3           ; restore text mode
    int 10h

    mov ax, 4C00h
    int 21h             ; exit

.note_off:
    mov ax, 0x0080         ; AH = release velocity, AL = Note Off
.send_note:
    mov dx, 0x330
    out dx, al
    mov al, [houseHeight + si]
    out dx, al
    mov al, ah
    out dx, al
    ret

houseHeight db 60, 50, 40, 80, 99, 60, 80, 90
frameIndex dw 0
noteTimer db 1            ; play on the first frame, then every 255 frames
