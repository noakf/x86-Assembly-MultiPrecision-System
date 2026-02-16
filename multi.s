global  main, print_multi, getmulti, rand_num, PRmulti
extern  printf, puts, fgets, strlen, malloc, free, strcmp, stdin

section .data
hex_fmt    db  "%02hhx", 0
err_msg    db "Invalid flag. Use -i or -r",10,0
input_error_msg db "second param went wrong"
str_i      db "-i",0
str_r      db "-r",0

LFSR_MASK    dw 0x002D 
LFSR_STATE   dw 0xACE1          
x_struct:
    db 5
    db 0xaa,1,2,0x44,0x4f

y_struct:
    db 6
    db 0xaa,1,2,3,0x44,0x4f

tmp_ptr dd 0
newline db 10, 0

section .bss
input_buf  resb 602        

section .text

; Convert ASCII hex to nibble
hex2nibble:
    cmp     al, '0'                   
    jb      .bad                      

    cmp     al, '9'                   
    jbe     .digit                    

    cmp     al, 'A'                   
    jb      .check_lower              

    cmp     al, 'F'                   
    jbe     .upper                    

.check_lower:
    cmp     al, 'a'                   
    jb      .bad

    cmp     al, 'f'                   
    ja      .bad

    sub     al, 'a' - 10              
    ret

.upper:
    sub     al, 'A' - 10              
    ret

.digit:
    sub     al, '0'                   
    ret

.bad:
    xor     al, al                    
    ret

; Print multi-precision number
print_multi:
    push    ebp
    mov     ebp, esp
    pushad
    mov     ebx, dword[ebp+8]          
    movzx   ecx, byte [ebx]   
    lea     esi, [ebx + ecx]      

.loop:
    cmp    ecx, 0                      
    jle    .done                       
    pushad                             
    movzx   edx, byte [esi]            
    push    edx                        
    push    hex_fmt                    
    call    printf
    add     esp, 8
    popad                              

    dec     esi                        
    dec     ecx                        
    jmp     .loop                      
.done:
    push    newline                    
    call    printf                     
    add     esp, 4                     
    popad                              
    pop     ebp                        
    ret                                

; Read hex string from input
getmulti:
    push    ebp                                
    mov     ebp, esp                           
    pushad
    push    dword [stdin]                      
    push    602                                
    push    input_buf                          
    call    fgets                              
    add     esp, 12                             
    test    eax, eax                           
    jz      .error                              

    push    input_buf                          
    call    strlen
    add     esp, 4
    mov     ecx, eax                           
    dec ecx                                    

.trim_ok:
    mov     eax, ecx                            
    add     eax, 1                              
    shr     eax, 1                              
    mov     ebx, eax                            
    push    ebx
    push ecx
    inc     eax                                 
    push    eax
    call    malloc                              
    add     esp, 4
    test    eax, eax                            
    jz      .error
    pop ecx
    pop     ebx
    mov     edi, eax                            
    mov     [edi], bl                           

    lea     esi, [edi + 1]                      

    lea     edx, [input_buf+ecx-1]              
    xor     ecx, ecx                            

.conv_loop:
    cmp     ecx, ebx
    jge     .done

    mov     al, [edx]                           
    call    hex2nibble                          
    mov     ah, al
    dec     edx

    xor     al, al
    cmp     edx, input_buf
    jb     .skip_high
    mov     al, [edx]                           
    call    hex2nibble                          
    dec     edx                                 
.skip_high:
    shl     al, 4                               
    or      al, ah                              

    mov     [esi + ecx], al                     

    inc     ecx                                 
    jmp     .conv_loop                          

.done:
    mov     [tmp_ptr], edi                      
    popad
    mov    eax, dword[tmp_ptr]
    pop     ebp
    ret

.error:
    xor     eax, eax                            
    popad
    pop     ebp
    ret

; Determine max/min operands
get_maxmin:
    movzx ecx, byte [eax]     
    movzx edx, byte [ebx]     

    cmp ecx, edx
    jae  .done                 
    xchg eax, ebx             

.done:
    ret

; Multi-precision addition
add_multi:
    push    ebp
    mov     ebp, esp

    push    ebx
    push    esi
    push    edi

    mov     eax, [ebp + 8]       
    mov     ebx, [ebp + 12]      
    call    get_maxmin           

    mov     esi, eax             
    mov     edi, ebx             

    movzx   ecx, byte [esi]      
    movzx   edx, byte [edi]      

    add     ecx, 1
    mov     ebx, ecx
    inc     ebx                  
    push    ecx
    push    ebx
    call    malloc
    add     esp, 4
    pop     ecx
    test    eax, eax
    jz      .fail

    mov     [eax], cl            

    lea     ebx, [eax + 1]       
    
    xor     ecx, ecx             
    xor     eax, eax             
    xor     edx, edx             
    mov     eax, 0
    
.loop_min:
    cmp     cl, byte[edi]        
    jae     .loop_remain
    mov     al, [esi + ecx+1]
    add     ax, dx               
    mov     dl, [edi + ecx+1]
    add     ax, dx               
    mov     dl, ah
    mov     [ebx + ecx], al
    inc     ecx
    mov     eax, 0
    jmp     .loop_min

.loop_remain:
    cmp     cl, byte [esi]      
    jae     .check_final_carry

    mov     al, [esi + ecx + 1]       
    add     ax, dx                    
    mov     dl, ah                    
    mov     ah, 0                     
    mov     [ebx + ecx], al           
    inc     ecx                       
    jmp     .loop_remain              
    

.check_final_carry:
    cmp     dl, 0                     
    je      .done                     
    mov     [ebx + ecx], dl           
 
    
.done:
    mov     eax, ebx
    sub     eax, 1               
    jmp     .ret

.fail:
    xor     eax, eax
.ret:
    pop     edi
    pop     esi
    pop     ebx
    pop     ebp
    ret

; LFSR random generator
rand_num:
    push ebx                                   
    mov     ax, [LFSR_STATE]                   
    shr     word[LFSR_STATE], 1                
    mov     bx, [LFSR_MASK]                    
    and     bx, ax                             
    jnp .skip_set                              
    or      word[LFSR_STATE], 0x8000           
.skip_set:
    mov     ax, [LFSR_STATE]                   
    pop ebx
    ret

; Generate random multi struct
PRmulti:
    push ebp
    mov ebp, esp
.loop_size:
    call rand_num                              
    cmp al, 0
    je .loop_size                              
    movzx esi, al
    add esi, 1                                 
    push esi
    call malloc                                
    pop esi
    mov edi, eax                               
    dec esi
    mov ebx, esi                               
    mov byte[edi], bl                          

.loop_generate:
    call rand_num                              
    cmp al, 0
    je .loop_generate                          
    mov byte[edi + esi], al                    
    dec esi
    jnz .loop_generate                         
    mov eax, edi                               
    pop ebp
    ret

; Program entry point
main:
    push    ebp            
    mov     ebp, esp       
    mov     eax, [ebp+8]            
    cmp     eax, 2                  
    jne     .default_mode           

    mov     eax, [ebp+12]           
    mov     eax, [eax + 4]          

    push    eax                     
    push    str_i
    call    strcmp
    add     esp, 8
    cmp     eax, 0
    je      .input_mode             

    mov     eax, [ebp+12]           
    mov     eax, [eax + 4]
    push    eax                     
    push    str_r
    call    strcmp
    add     esp, 8
    cmp     eax, 0
    je      .random_mode            

    push    err_msg
    call    puts
    add     esp, 4
    jmp     .exit

.input_mode:

    call    getmulti                    
    test    eax, eax
    jz      .input_error
    mov     ebx, eax                    

    call    getmulti                    
    test    eax, eax
    jz      .input_error
    mov     esi, eax
    push    ebx
    call    print_multi
    add     esp, 4

    push    esi                        
    call    print_multi                
    add     esp, 4                     

    push    esi                        
    push    ebx                        
    call    add_multi                  
    add     esp, 8                     
    push    eax                        
    call    print_multi                
    add     esp, 4                     
    jmp     .exit                      

.input_error:
    push input_error_msg
    call puts 
    add esp, 4
    jmp .exit

.random_mode:
    call    PRmulti                    
    mov     ebx, eax                   
    push    eax                        
    call    print_multi                

    call    PRmulti                    
    test    eax, eax
    jz      .exit
    push    eax                        
    call    print_multi                

    call    add_multi
    add     esp, 8
    push    eax
    call    print_multi
    add     esp, 4
    jmp     .exit

.default_mode:
    push    x_struct                 
    call    print_multi              
    add     esp, 4                   

    push    y_struct                 
    call    print_multi              
    add     esp, 4                   

    push    y_struct                 
    push    x_struct                 
    call    add_multi                
    add     esp, 8                   

    push    eax                      
    call    print_multi              
    add     esp, 4                   

.exit:
    xor     eax, eax
    pop     ebp
    ret