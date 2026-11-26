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

    mov al, 11          ; color blue
    mov cx, 320*120     ; sky
    rep stosb

    mov al, 2           ; color green
    mov cx, 320*80      ; ground
    rep stosb


    mov word [idx], 5       ; house amount
    mov word [xPos], 0     ; house x position
.draw_house:
    add word [xPos], 20     ; house offset
    
    mov si, word [idx]      ; house index
    imul si, si, 2
    
    mov bx, [houseHeight + si]   ; house wall height
    mov di, 120                   ;  to ground
    sub di, [houseHeight + si]    ; minus house height
    imul di, di, 320              ; multiply by 320 to get the y position

    add di, [xPos]          ; house x position

    mov al, 4               ; house color red

    mov bx, [houseHeight + si]   ; house wall height

.house_wall:

    mov cx, [houseWidth + si]    ; house wall width
    rep stosb
    
    add di, 320
    sub di, [houseWidth + si]
    
    dec bx
    jnz .house_wall

    dec word [idx]
    jnz .draw_house
  ;  inc word [carX]
  ;  and word [carX], 0xff
    


.wait_end:
    in al, dx
    test al, 8
    jnz .wait_end

.wait_start:
    in al, dx
    test al, 8
    jz .wait_start






;.draw_line
;    mov al, bl
;    mov cx, 320
;    rep stosb
;   
;    dec bx
;    jnz .draw_line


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



    ret
    

xPos dw 10
yPos dw 80
houseWidth dw 15, 15, 15, 15, 15, 15, 15
houseHeight dw 50, 50, 80, 100, 90, 80, 80
idx dw 0