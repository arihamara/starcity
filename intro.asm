bits 16
org 100h

    mov ax, 13h         ; 320×200, 256 colors
    int 10h

    mov ax, 0A000h
    mov es, ax          ; ES = video memory
    cld

    mov dx, 3DAh

 

.frame:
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

    mov word [idx], 7       ; house amount
    mov word [xPos], 60     ; house x position
.draw_house:
    add word [xPos], 20     ; house offset
    
    mov si, word [idx]      ; house index
    imul si, si, 2
    
    mov di, 120                   ;  to ground
    sub di, [houseHeight + si]    ; minus house height
    imul di, di, 320              ; multiply by 320 to get the y position

    add di, [xPos]          ; house x position

    mov al, 0xf+10               ; house color grey
    mov ah, 0x1d               ; house window color white

    mov bx, [houseHeight + si]   ; house wall height

.house_wall:
    mov cx, 15
    rep stosb              ; fill the whole row with AL
    add di, 320
    sub di, 15
    xchg al, ah            ; switch colors for the next row
    dec bx
    jnz .house_wall


    dec word [idx]
    jnz .draw_house

    ; Copy the water reflection.
    push ds
    push es
    pop ds

    mov si, 119 * 320       ; first source row: just above the water
    mov di, 120 * 320 - 2      ; first destination row: water surface
    mov bx, 80              ; rows 120 through 199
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



    ; Check keyboard without waiting.
    mov ah, 1
    int 16h
    jz .frame           ; no key: next frame

    xor ah, ah
    int 16h             ; read pressed key
    cmp al, 27          ; Escape?
    jne .frame

    mov ax, 3           ; restore text mode
    int 10h

    mov ax, 4C00h
    int 21h             ; exit

xPos dw 10
houseHeight dw 50, 50, 40, 80, 99, 60, 80, 90, 50, 40
idx dw 0
frameIndex dw 0
