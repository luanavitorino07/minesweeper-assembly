; ============================================================================
;  JARDIM SECRETO  -  Campo Minado em Assembly para o Processador do ICMC
;  SSC0513 - Organizacao e Arquitetura de Computadores
; ----------------------------------------------------------------------------
; AUTORES
; Emerson Camilo Pizarro Laquise - Nº USP: 17983986
; Luana Assunção Vitorino - Nº USP: 17906825
; Pedro de Freitas Sena - Nº USP: 17864854
; ============================================================================

jmp main

; ------------------------------ VARIAVEIS ---------------------------------------

curX:      var #1            ; coluna do cursor (0..7)
curY:      var #1            ; linha do cursor (0..7)
cellState: var #64           ; estado das casas: 0 tapada | 1 aberta | 2 bandeira

mineBoard: var #64           ; onde estao as minas
cellNumber: var #64          ; minas vizinhas

seed: var #1

fillTop:   var #1            ; quantos itens tem na pilha/ultima pos livre
fillStack: var #64           ; pilha

flagCount:   var #1          ; bandeiras colocadas 
ticks:       var #1          ; voltas do GameLoop desde o ultimo segundo
seconds:     var #1          ; 
ticksPerSec: var #1          ; voltas do GameLoop que valem 1 segundo
static ticksPerSec, #15890
totalMines:  var #1          ; total de minas da partida
static totalMines, #10


; Tiles: 4 palavras (TL, TR, BL, BR) = caractere + cor. Indice do tile:
;   0 tapada | 1 vazia | 2 bandeira | 3 planta | 4 errada | 5 cresceu | 6-11 numeros 1-6
tileTab:   var #48
static tileTab + #0, #2561   ; 0: tapada
static tileTab + #1, #2562
static tileTab + #2, #2563
static tileTab + #3, #2564
static tileTab + #4, #261   ; 1: vazia
static tileTab + #5, #262
static tileTab + #6, #263
static tileTab + #7, #264
static tileTab + #8, #265   ; 2: bandeira
static tileTab + #9, #2314
static tileTab + #10, #267
static tileTab + #11, #268
static tileTab + #12, #3341   ; 3: planta
static tileTab + #13, #3342
static tileTab + #14, #3343
static tileTab + #15, #3344
static tileTab + #16, #2321   ; 4: errada
static tileTab + #17, #2322
static tileTab + #18, #2323
static tileTab + #19, #2324
static tileTab + #20, #2325   ; 5: cresceu
static tileTab + #21, #2326
static tileTab + #22, #2327
static tileTab + #23, #2328
static tileTab + #24, #3681   ; 6: numero 1
static tileTab + #25, #3682
static tileTab + #26, #3683
static tileTab + #27, #3684
static tileTab + #28, #2917   ; 7: numero 2
static tileTab + #29, #2918
static tileTab + #30, #2919
static tileTab + #31, #2920
static tileTab + #32, #2409   ; 8: numero 3
static tileTab + #33, #2410
static tileTab + #34, #2411
static tileTab + #35, #2412
static tileTab + #36, #3437   ; 9: numero 4
static tileTab + #37, #3438
static tileTab + #38, #3439
static tileTab + #39, #3440
static tileTab + #40, #113   ; 10: numero 5
static tileTab + #41, #114
static tileTab + #42, #115
static tileTab + #43, #116
static tileTab + #44, #1653   ; 11: numero 6
static tileTab + #45, #1654
static tileTab + #46, #1655
static tileTab + #47, #1656

; Cantos da moldura do cursor / da grade: TL, TR, BL, BR
ringFrame: var #4
static ringFrame + #0, #27
static ringFrame + #1, #28
static ringFrame + #2, #29
static ringFrame + #3, #30
ringGrid:  var #4
static ringGrid + #0, #31
static ringGrid + #1, #31
static ringGrid + #2, #31
static ringGrid + #3, #31

; Textos (so MAIUSCULAS e sem acentos: as minusculas viraram numeros)
strTit1:   string "J A R D I M"
strTit2:   string "S E C R E T O"
strHist:   string "A UFSCAR PLANTOU MINAS NO BLOCO 3..."

strBox1:   string "+----------+"
strBox2:   string "|          |"

strPlay:   string "PLAY"
strHint:   string "PRESSIONE ESPACO"

strPontos: string "PONTOS"
strZero:   string "00000"

strPlant:  string "PLANTAS"
strQtd:    string "08"

strCtl1:   string "WASD MOVER"
strCtl2:   string "ESPACO CAVAR"
strCtl3:   string "F MARCAR"
strCtl4:   string "R REINICIAR"
strCtl5:   string "Q SAIR"

strFlags:  string "BANDEIRAS"
strTempo:  string "TEMPO"

strGameOver1:   string "G A M E"
strGameOver2:   string "O V E R"
strHistGO:      string "O ICMC FOI DESTRUIDO PELAS BOMBAS..."

strVictory1:   string "V O C E"
strVictory2:   string "V E N C E U"
strHistVictory:      string "PARABENS! VOCE SALVOU O ICMC DAS BOMBAS!"

strReplay:   string "R OU Q PARA JOGAR NOVAMENTE"


; ------------------------------ PRINCIPAL -----------------------------------


main:
	call MusicMenu
	call ShowCover            ; tela inicial com o botao PLAY
	call WaitSpace            ; espera ESPACO


NewGame:                      ; (tambem e' o destino da tecla R)
	call ClearScreen
	call InitGame
	call GenerateMines
	call CalcNumbers   
	call DrawLattice
	call DrawBoard
	call DrawHud
	loadn r2, #0              ; r2 = 0 -> liga o cursor
	call DrawCursor

GameLoop:
	inchar r0                 ; 255 = nenhuma tecla
	loadn r1, #255
	cmp r0, r1
	jeq GameTick

	loadn r1, #119            ; 'w'
	cmp r0, r1
	jeq KeyUp
	loadn r1, #87             ; 'W'
	cmp r0, r1
	jeq KeyUp
	loadn r1, #115            ; 's'
	cmp r0, r1
	jeq KeyDown
	loadn r1, #83             ; 'S'
	cmp r0, r1
	jeq KeyDown
	loadn r1, #97             ; 'a'
	cmp r0, r1
	jeq KeyLeft
	loadn r1, #65             ; 'A'
	cmp r0, r1
	jeq KeyLeft
	loadn r1, #100            ; 'd'
	cmp r0, r1
	jeq KeyRight
	loadn r1, #68             ; 'D'
	cmp r0, r1
	jeq KeyRight
	loadn r1, #32             ; ESPACO = cavar
	cmp r0, r1
	jeq KeyDig
	loadn r1, #102            ; 'f'
	cmp r0, r1
	jeq KeyFlag
	loadn r1, #70             ; 'F'
	cmp r0, r1
	jeq KeyFlag
	loadn r1, #114            ; 'r'
	cmp r0, r1
	jeq KeyNewGame
	loadn r1, #82             ; 'R'
	cmp r0, r1
	jeq KeyNewGame
	loadn r1, #113            ; 'q' sair para a tela inicial
	cmp r0, r1
	jeq KeyMenu
	loadn r1, #81             ; 'Q'
	cmp r0, r1
	jeq KeyMenu
	jmp GameLoop
GameTick:
    loadn r1, #999
    load r2, seconds
    cmp r1, r2
    jeq GameOver

    call Delay
    call TimerTick
    jmp GameLoop
KeyNewGame:
    load r1, seconds
    store seed, r1
    jmp NewGame
KeyMenu:
	call ClearScreen
	jmp main
	
; ---------------------------------------- MOVIMENTOS DO CURSOR ----------------------------------------

;desliga a moldura
;muda a posicao
;liga de novo

KeyUp:
	load r1, curY
	loadn r2, #0
	cmp r1, r2                ; ja esta na borda de cima?
	jeq GameLoop

	loadn r2, #1              ; r2 = 1 -> desliga moldura
	call DrawCursor
	load r1, curY
	dec r1
	store curY, r1
	loadn r2, #0
	call DrawCursor
	jmp GameLoop

KeyDown:
	load r1, curY
	loadn r2, #7
	cmp r1, r2
	jeq GameLoop

	loadn r2, #1
	call DrawCursor
	load r1, curY
	inc r1
	store curY, r1
	loadn r2, #0
	call DrawCursor
	jmp GameLoop

KeyLeft:
	load r1, curX
	loadn r2, #0
	cmp r1, r2
	jeq GameLoop

	loadn r2, #1
	call DrawCursor
	load r1, curX
	dec r1
	store curX, r1
	loadn r2, #0
	call DrawCursor
	jmp GameLoop

KeyRight:
	load r1, curX
	loadn r2, #7
	cmp r1, r2
	jeq GameLoop

	loadn r2, #1
	call DrawCursor
	load r1, curX
	inc r1
	store curX, r1
	loadn r2, #0
	call DrawCursor
	jmp GameLoop

; ---- ESPACO: abre casas tapadas (estado 0 -> 1) ----
KeyDig:
	call CurCellAddr          ; r5 = endereco do estado da casa do cursor
	loadi r6, r5
	loadn r7, #0
	cmp r6, r7
	jne GameLoop              ; ja aberta ou com bandeira: nada


    push r5

    loadn r6, #cellState 
    sub r5, r5, r6   ; para descobrir o indice

    loadn r6, #mineBoard
    add r6, r6, r5   ; procura o indice no mapa das minas
    loadi r7, r6

    pop r5

    loadn r6, #1
    cmp r7, r6
    jeq KeyGameOver

    loadn r6, #1
    storei r5, r6
    call RedrawCurCell

	loadn r6, #cellState
    sub r5, r5, r6            
    loadn r6, #cellNumber
    add r6, r6, r5            
    loadi r6, r6              
    loadn r7, #0
    cmp r6, r7
    jne KeyDigCheck              
    mov r0, r5               
    call FloodFill
KeyDigCheck:
    call CheckWin             ; r0 = 1  venceu
    loadn r1, #1
    cmp r0, r1
    jne GameLoop              ; nao venceu
    call Victory              ; venceu
    jmp EndLoop               ; trava o jogo
KeyGameOver:
	loadn r6, #3              
	storei r5, r6             
	call RedrawCurCell
	call GameOver
	jmp EndLoop
KeyFlag:
	call CurCellAddr
	loadi r6, r5
	loadn r7, #1
	cmp r6, r7
	jeq GameLoop
	loadn r7, #2
	sub r6, r7, r6            ; 2 - estado: 0 vira 2 e 2 vira 0
	storei r5, r6
	load r1, flagCount       
	loadn r7, #2
	cmp r6, r7
	jeq KF_add                
	dec r1                    
	jmp KF_save
KF_add:
	inc r1                    ; bandeira colocada
KF_save:
	store flagCount, r1
	call RedrawCurCell
	call DrawFlags          
	jmp GameLoop


;loop depois de game over, só aceita r e q
EndLoop:
	inchar r0                 
	loadn r1, #114            ; 'r'
	cmp r0, r1
	jeq KeyNewGame
	loadn r1, #82             ; 'R'
	cmp r0, r1
	jeq KeyNewGame
	loadn r1, #113            ; 'q'
	cmp r0, r1
	jeq KeyMenu
	loadn r1, #81             ; 'Q'
	cmp r0, r1
	jeq KeyMenu
	jmp EndLoop             




; -------------------------------------- ROTINAS  ---------------------------------------------

; Limpa a tela inteira (escreve espaco nas 1200 posicoes)
ClearScreen:
	push r0
	push r1
	push r2
	loadn r0, #32
	loadn r1, #0
	loadn r2, #1200
CS_loop:
	outchar r0, r1
	inc r1
	cmp r1, r2
	jne CS_loop
	pop r2
	pop r1
	pop r0
	rts

; Imprime string: r0 = posicao na tela, r1 = endereco da string, r2 = cor
PrintStr:
	push r0
	push r1
	push r3
	push r4
	loadn r3, #0              ; terminador
PS_loop:
	loadi r4, r1
	cmp r4, r3
	jeq PS_end
	add r4, r4, r2
	outchar r4, r0
	inc r0
	inc r1
	jmp PS_loop
PS_end:
	pop r4
	pop r3
	pop r1
	pop r0
	rts

; imprime numero de 2 digitos, r0 = posicao, r1 = valor, r2 = cor
PrintNum2:
	push r0
	push r3
	push r4
	push r5
	loadn r3, #10
	div r4, r1, r3            
	mod r5, r1, r3            
	loadn r3, #48             
	add r4, r4, r3
	add r5, r5, r3
	add r4, r4, r2          
	add r5, r5, r2
	outchar r4, r0
	inc r0
	outchar r5, r0
	pop r5
	pop r4
	pop r3
	pop r0
	rts

; Imprime numero de 3 digitos, r0 = posicao, r1 = valor, r2 = cor
PrintNum3:
	push r0
	push r3
	push r4
	push r5
	push r6
	loadn r3, #100
	div r4, r1, r3            
	mod r5, r1, r3            
	loadn r3, #10
	div r6, r5, r3            
	mod r5, r5, r3            
	loadn r3, #48
	add r4, r4, r3
	add r6, r6, r3
	add r5, r5, r3
	add r4, r4, r2
	add r6, r6, r2
	add r5, r5, r2
	outchar r4, r0
	inc r0
	outchar r6, r0
	inc r0
	outchar r5, r0
	pop r6
	pop r5
	pop r4
	pop r3
	pop r0
	rts


; Espera o jogador apertar ESPACO
WaitSpace:
	push r0
	push r1
	push r2
	loadn r2, #0
WS_loop:
	inc r2
	inchar r0
	loadn r1, #32
	cmp r0, r1
	jne WS_loop
	store seed, r2
	pop r2
	pop r1
	pop r0
	rts

; Desenha um tile 2x2: r0 = indice do tile (tileTab), r1 = posicao do canto sup. esq.
DrawTile:
	push r1
	push r2
	push r3
	push r4
	loadn r2, #4
	mul r2, r0, r2            ; indice * 4
	loadn r3, #tileTab
	add r3, r3, r2            ; r3 = endereco das 4 palavras do tile
	loadi r4, r3              ; TL
	outchar r4, r1
	inc r3
	loadi r4, r3              ; TR (posicao + 1)
	inc r1
	outchar r4, r1
	inc r3
	loadi r4, r3              ; BL (posicao + 40)
	loadn r2, #39
	add r1, r1, r2
	outchar r4, r1
	inc r3
	loadi r4, r3              ; BR (posicao + 41)
	inc r1
	outchar r4, r1
	pop r4
	pop r3
	pop r2
	pop r1
	rts

; Tela inicial: titulo, historia, botao PLAY e faixa de jardim 
ShowCover:
	push r0
	push r1
	push r2
	push r6
	call ClearScreen
	loadn r6, #0              ; r6 = coluna da casa (0..19)
SC_ground:
	loadn r1, #880            ; linha 22: pasto
	loadn r2, #2
	mul r2, r6, r2
	add r1, r1, r2
	loadn r0, #0
	call DrawTile
	loadn r1, #960            ; linha 24: terra
	add r1, r1, r2
	loadn r0, #1
	call DrawTile
	loadn r1, #1040           ; linha 26: terra
	add r1, r1, r2
	loadn r0, #1
	call DrawTile
	loadn r1, #1120           ; linha 28: terra
	add r1, r1, r2
	loadn r0, #1
	call DrawTile
	inc r6
	loadn r0, #20
	cmp r6, r0
	jne SC_ground

	loadn r0, #3              ; plantas sobre o pasto (linha 20)
	loadn r1, #804
	call DrawTile
	loadn r1, #812
	call DrawTile
	loadn r1, #828
	call DrawTile
	loadn r1, #834
	call DrawTile
	loadn r0, #2              ; uma bandeira entre elas
	loadn r1, #820
	call DrawTile

	loadn r0, #134            ; titulo (linha 3, col 14) amarelo
	loadn r1, #strTit1
	loadn r2, #2816
	call PrintStr
	loadn r0, #213            ; (linha 5, col 13)
	loadn r1, #strTit2
	call PrintStr
	loadn r0, #364            ; historia (linha 9, col 4) branco
	loadn r1, #strHist
	loadn r2, #0
	call PrintStr
	loadn r0, #494            ; botao (linhas 12-14, col 14) lima
	loadn r1, #strBox1
	loadn r2, #2560
	call PrintStr
	loadn r0, #534
	loadn r1, #strBox2
	call PrintStr
	loadn r0, #574
	loadn r1, #strBox1
	call PrintStr
	loadn r0, #538            ; PLAY (linha 13, col 18) amarelo
	loadn r1, #strPlay
	loadn r2, #2816
	call PrintStr
	loadn r0, #652            ; dica (linha 16, col 12) cinza
	loadn r1, #strHint
	loadn r2, #2048
	call PrintStr
	pop r6
	pop r2
	pop r1
	pop r0
	rts


GameOver:
	push r0
	push r1
	push r2

	call MusicGameOver

	loadn r2, #2304
	loadn r0, #867
	loadn r1, #strGameOver1
	call PrintStr
	loadn r0, #907
	loadn r1, #strGameOver2
	call PrintStr

	loadn r2, #0
	loadn r0, #1120
	loadn r1, #strHistGO
	call PrintStr
	loadn r0, #1165
	loadn r1, #strReplay
	call PrintStr

	pop r2
	pop r1
	pop r0

	rts

Victory:
	push r0
	push r1
	push r2


	call MusicVictory


	loadn r2, #2560           
	loadn r0, #867            
	loadn r1, #strVictory1
	call PrintStr
	loadn r0, #907            
	loadn r1, #strVictory2
	call PrintStr

	loadn r2, #0              
	loadn r0, #1120           
	loadn r1, #strHistVictory
	call PrintStr
	loadn r0, #1165          
	loadn r1, #strReplay
	call PrintStr

	pop r2
	pop r1
	pop r0
	rts

; Zera as casas e coloca o cursor em (0,0)
InitGame:
	push r0
	push r1
	push r2
	push r3
	push r4
	push r5
	loadn r0, #cellState
	loadn r4, #mineBoard
	loadn r5, #cellNumber

	loadn r1, #0
	loadn r2, #64
IG_loop:
	storei r0, r1
	inc r0

	storei r4, r1
	inc r4

	storei r5, r1
	inc r5

	dec r2
	loadn r3, #0
	cmp r2, r3
	jne IG_loop

	store curX, r1
	store curY, r1
	store flagCount, r1   
	store ticks, r1           
	store seconds, r1         
	pop r5
	pop r4
	pop r3
	pop r2
	pop r1
	pop r0
	rts

; Desenha a grade 25x25 (marrom): cruz onde linha e coluna sao multiplos de 3
DrawLattice:
	push r0
	push r1
	push r2
	push r3
	push r4
	push r5
	loadn r0, #0              ; r0 = linha da grade (0..24)
DL_row:
	loadn r1, #0              ; r1 = coluna da grade (0..24)
DL_col:
	loadn r2, #3
	mod r3, r0, r2            ; linha % 3
	mod r4, r1, r2            ; coluna % 3
	loadn r5, #0
	cmp r3, r5
	jne DL_notH
	cmp r4, r5
	jne DL_isH
	loadn r5, #31             ; cruz
	jmp DL_draw
DL_isH:
	loadn r5, #25             ; linha horizontal
	jmp DL_draw
DL_notH:
	cmp r4, r5
	jne DL_next
	loadn r5, #26             ; linha vertical
DL_draw:
	loadn r2, #256
	add r5, r5, r2            ; + cor marrom
	loadn r2, #2
	add r2, r2, r0            ; (2 + linha)
	loadn r3, #40
	mul r2, r2, r3
	add r2, r2, r1
	inc r2                    ; + 1 (coluna de origem)
	outchar r5, r2
DL_next:
	inc r1
	loadn r2, #25
	cmp r1, r2
	jne DL_col

	inc r0
	cmp r0, r2
	jne DL_row

	pop r5
	pop r4
	pop r3
	pop r2
	pop r1
	pop r0
	rts

; Desenha a casa (r0 = cx, r1 = cy) de acordo com cellState (estado = indice do tile)
DrawCellXY:
	push r0
	push r1
	push r2
	push r3
	push r4
	loadn r2, #8
	mul r2, r1, r2
	add r2, r2, r0            ; indice = cy*8 + cx
	loadn r3, #cellState
	add r3, r3, r2
	loadi r3, r3              ; r3 = estado

	loadn r4, #1
	cmp r3, r4                ; o estado é aberta?
	jne DCX_tile              ; deixa como ta

	loadn r3, #cellNumber
	add r3, r3, r2            
	loadi r3, r3              

	loadn r4, #0
	cmp r3, r4                ; se não tiver nenhuma mina
	jeq DCX_empty             

	loadn r4, #6
	cmp r3, r4                ; se tiver
	jle DCX_num               
	mov r3, r4                

DCX_num:
	loadn r4, #5
	add r3, r3, r4            ; tile = n + 5
	jmp DCX_tile
DCX_empty:
	loadn r3, #1              ; tile da casa vazia
DCX_tile:
	loadn r2, #3              ; posicao = (3*cy + 3)*40 + 3*cx + 2
	mul r1, r1, r2
	add r1, r1, r2
	loadn r2, #40
	mul r1, r1, r2
	loadn r2, #3
	mul r0, r0, r2
	add r1, r1, r0
	loadn r2, #2
	add r1, r1, r2
	mov r0, r3                ; r0 = indice do tile
	call DrawTile
	pop r4
	pop r3
	pop r2
	pop r1
	pop r0
	rts


; Desenha o tabuleiro inteiro (8x8)
DrawBoard:
	push r0
	push r1
	push r6
	push r7
	loadn r6, #0              ; cy
DB_row:
	loadn r7, #0              ; cx
DB_col:
	mov r0, r7
	mov r1, r6
	call DrawCellXY
	inc r7
	loadn r0, #8
	cmp r7, r0
	jne DB_col
	inc r6
	cmp r6, r0
	jne DB_row
	pop r7
	pop r6
	pop r1
	pop r0
	rts

; informacoes a direita do tabuleiro - cada +40 no r0 e uma linha
DrawHud:
	push r0
	push r1
	push r2

	loadn r2, #2048
	loadn r0, #267
	loadn r1, #strCtl1
	call PrintStr
	loadn r0, #307
	loadn r1, #strCtl2
	call PrintStr
	loadn r0, #347
	loadn r1, #strCtl3
	call PrintStr
	loadn r0, #387
	loadn r1, #strCtl4
	call PrintStr
	loadn r0, #427
	loadn r1, #strCtl5
	call PrintStr
	loadn r0, #507           
	loadn r1, #strFlags
	call PrintStr
	loadn r0, #627          
	loadn r1, #strTempo
	call PrintStr
	call DrawFlags
	call DrawTimer
	pop r2
	pop r1
	pop r0
	rts

; Moldura 4x4 ao redor de uma casa: r0 = posicao do canto sup. esq. da moldura,
; r1 = cor (0 branco / 256 marrom), r2 = 0 cantos em L (moldura) | 1 cruzes (grade)
DrawRing:
	push r3
	push r4
	push r5
	loadn r3, #ringFrame
	loadn r4, #0
	cmp r2, r4
	jeq DR_go
	loadn r3, #ringGrid
DR_go:
	loadi r4, r3              ; canto TL
	add r4, r4, r1
	outchar r4, r0
	inc r3
	loadi r4, r3              ; canto TR (+3)
	add r4, r4, r1
	loadn r5, #3
	add r5, r0, r5
	outchar r4, r5
	inc r3
	loadi r4, r3              ; canto BL (+120)
	add r4, r4, r1
	loadn r5, #120
	add r5, r0, r5
	outchar r4, r5
	inc r3
	loadi r4, r3              ; canto BR (+123)
	add r4, r4, r1
	loadn r5, #123
	add r5, r0, r5
	outchar r4, r5
	loadn r4, #25             ; lados horizontais (H)
	add r4, r4, r1
	loadn r5, #1
	add r5, r0, r5
	outchar r4, r5
	inc r5
	outchar r4, r5
	loadn r5, #121
	add r5, r0, r5
	outchar r4, r5
	inc r5
	outchar r4, r5
	loadn r4, #26             ; lados verticais (V)
	add r4, r4, r1
	loadn r5, #40
	add r5, r0, r5
	outchar r4, r5
	loadn r5, #80
	add r5, r0, r5
	outchar r4, r5
	loadn r5, #43
	add r5, r0, r5
	outchar r4, r5
	loadn r5, #83
	add r5, r0, r5
	outchar r4, r5
	pop r5
	pop r4
	pop r3
	rts

; Liga (r2 = 0) ou desliga (r2 = 1) a moldura do cursor na casa (curX, curY)
DrawCursor:
	push r0
	push r1
	push r3
	push r4
	load r3, curX
	load r4, curY
	loadn r0, #3              ; posicao = (2 + 3*cy)*40 + 1 + 3*cx
	mul r4, r4, r0
	loadn r0, #2
	add r4, r4, r0
	loadn r0, #40
	mul r4, r4, r0
	loadn r0, #3
	mul r3, r3, r0
	add r4, r4, r3
	inc r4
	mov r0, r4
	loadn r1, #0              ; ligado: branco
	loadn r3, #0
	cmp r2, r3
	jeq DC_go
	loadn r1, #256            ; desligado: volta ao marrom da grade
DC_go:
	call DrawRing
	pop r4
	pop r3
	pop r1
	pop r0
	rts

; r5 = endereco do estado da casa do cursor
CurCellAddr:
	push r0
	push r1
	load r0, curY
	loadn r1, #8
	mul r0, r0, r1
	load r1, curX
	add r0, r0, r1
	loadn r5, #cellState
	add r5, r5, r0
	pop r1
	pop r0
	rts

; Redesenha so a casa do cursor
RedrawCurCell:
	push r0
	push r1
	load r0, curX
	load r1, curY
	call DrawCellXY
	pop r1
	pop r0
	rts

DrawFlags:
	push r0
	push r1
	push r2
	push r3
	load r3, totalMines
	load r1, flagCount
	cmp r1, r3
	jgr DF_zero               ; mostra 0 se mais bandeira que mina
	sub r1, r3, r1            
	jmp DF_print
DF_zero:
	loadn r1, #0
DF_print:
	loadn r2, #2816          
	loadn r0, #547           
	call PrintNum2            
	loadn r0, #549
	loadn r1, #47             
	add r1, r1, r2
	outchar r1, r0           
	loadn r0, #550
	mov r1, r3               
	call PrintNum2            
	pop r3
	pop r2
	pop r1
	pop r0
	rts

TimerTick:
	push r0
	push r1
	load r0, ticks
	inc r0
	load r1, ticksPerSec
	cmp r0, r1
	jne TT_save               
	loadn r0, #0
	store ticks, r0           
	load r0, seconds
	loadn r1, #999
	cmp r0, r1
	jeq TT_end                
	inc r0
	store seconds, r0
	call DrawTimer            
	jmp TT_end
TT_save:
	store ticks, r0
TT_end:
	pop r1
	pop r0
	rts

DrawTimer:
	push r0
	push r1
	push r2
	load r1, seconds
	loadn r2, #2816
	loadn r0, #667            
	call PrintNum3
	pop r2
	pop r1
	pop r0
	rts

;--------------------------------------------------- ROTINAS LOGICAS ------------------------------------------------------------

GenerateMines:
	push r0
	push r1
	push r2
	push r3
	push r4
	push r5


	loadn r2, #0
	load r3, totalMines
mineLoop: 
	call NextMine
	load r1, seed
	loadn r0, #mineBoard
	add r0, r0, r1
	loadi r4, r0
	loadn r5, #1
	cmp r4, r5
	jeq mineLoop

	storei r0, r5

	inc r2
	cmp r2, r3
	jne mineLoop

	pop r5
	pop r4
	pop r3
	pop r2
	pop r1
	pop r0
	rts

;formula q escolhemos = (17 * seed) + 23 mod 64
NextMine:
	push r0
	push r1

	load r0, seed

	loadn r1, #17
	mul r0, r0, r1

	loadn r1, #23
	add r0, r0, r1

	loadn r1, #64
	mod r0, r0, r1

	store seed, r0


	pop r1
	pop r0
	rts

; r0 = 1 - venceu, r0 = 0 ainda falta casa 
CheckWin:
	push r1
	push r2
	push r3
	loadn r1, #0              ; contador de casa
CW_loop:
	loadn r2, #mineBoard
	add r2, r2, r1            ; 
	loadi r2, r2              ; r2 = tem mina? 
	loadn r3, #1
	cmp r2, r3
	jeq CW_next               ; se tiver mina pula pra prox

	loadn r2, #cellState
	add r2, r2, r1            
	loadi r2, r2              ; r2 = estado da casa
	cmp r2, r3                
	jne CW_no                 ; se != 1 não venceu 
CW_next:
	inc r1                    ; i++
	loadn r2, #64
	cmp r1, r2
	jne CW_loop               ; ate i = 64

	loadn r0, #1              ; passou tds as casas, venceu
	jmp CW_end
CW_no:
	loadn r0, #0              
CW_end:
	pop r3
	pop r2
	pop r1
	rts


;acha a posição das casas vzinhas
NeighborIdx:
	push r5
	push r6
	loadn r4, #0              ; assume "nao existe" (so vira 1 no final)
	loadn r5, #4
	cmp r2, r5
	jeq NI_end                ; k = 4 e' a propria casa: fica r4 = 0

	loadn r5, #3
	mod r6, r2, r5            ; descobre a posiçãp
	div r3, r2, r5            
	add r6, r6, r0            
	add r3, r3, r1            

	loadn r5, #0			  ;verifica se o vizinho ta dentro do tabuleiro
	cmp r6, r5
	jeq NI_end                
	cmp r3, r5
	jeq NI_end                
	loadn r5, #8
	cmp r6, r5
	jgr NI_end                
	cmp r3, r5
	jgr NI_end                

	mul r3, r3, r5            
	add r3, r3, r6            
	loadn r5, #9
	sub r3, r3, r5            
	loadn r4, #1           ; vizinho existe   
NI_end:
	pop r6
	pop r5
	rts

; conta quantas casas vizinhas tem mina
CountNeighbors:
	push r3
	push r4
	push r5
	push r6
	loadn r5, #0              ; r5 = contagem de minas
	loadn r2, #0              ; r2 = vizinhos, começa no 0, (topo-esquerda)
CN_loop:
	call NeighborIdx          ; r3 = posição da vizinha, r4 = vizinha existe
	loadn r6, #1
	cmp r4, r6				
	jne CN_next               ; se a casa vizinha não existe, pula pra prox
	loadn r6, #mineBoard
	add r6, r6, r3            
	loadi r6, r6              
	add r5, r5, r6            ; soma a qtd de mina
CN_next:
	inc r2                    
	loadn r6, #9
	cmp r2, r6
	jne CN_loop               ; repete ate k = 9
	mov r2, r5                
	pop r6
	pop r5
	pop r4
	pop r3
	rts

;conta as minas de td o tabuleiro
CalcNumbers:
	push r0
	push r1
	push r2
	push r3
	push r4
	loadn r1, #0              
CB_row:
	loadn r0, #0              
CB_col:
	call CountNeighbors       ; guarda em r2 as minas de x, y
	loadn r3, #8
	mul r3, r1, r3
	add r3, r3, r0           
	loadn r4, #cellNumber
	add r4, r4, r3             
	storei r4, r2             ;guarda em cellNumber[i]
	inc r0                    
	loadn r3, #8
	cmp r0, r3
	jne CB_col                
	inc r1                    
	cmp r1, r3                
	jne CB_row                
	pop r4
	pop r3
	pop r2
	pop r1
	pop r0
	rts


FsPush:
	push r3
	push r4
	load r3, fillTop          ; r3 = topo da pilha
	loadn r4, #fillStack      ; 
	add r4, r4, r3            ; r4 = endereco da posicao livre
	storei r4, r2             ; coloca o valor no topo da pilha
	inc r3                    ; topo + 1
	store fillTop, r3         ; guarda o novo topo
	pop r4
	pop r3
	rts


FsPop:
	push r3
	push r4
	load r3, fillTop
	dec r3                    
	store fillTop, r3        
	loadn r4, #fillStack
	add r4, r4, r3            
	loadi r2, r4              
	pop r4
	pop r3
	rts

; abre as casas vazias automaticamente
FloodFill:
	push r0
	push r1
	push r2
	push r3
	push r4
	push r5
	push r6
	push r7
	loadn r1, #0
	store fillTop, r1         ; zera a pilha
	mov r2, r0
	call FsPush               ; empilha a casa inicial
FF_loop:
	load r1, fillTop
	loadn r2, #0
	cmp r1, r2
	jeq FF_end                ; acaba se a pilha estiver vazia
	call FsPop               
	loadn r3, #8
	mod r0, r2, r3            
	div r1, r2, r3            
	loadn r7, #0              
FF_k:
	mov r2, r7                
	call NeighborIdx          
	loadn r5, #1
	cmp r4, r5
	jne FF_next               

	loadn r5, #cellState
	add r5, r5, r3            
	loadi r6, r5              
	loadn r2, #0
	cmp r6, r2
	jne FF_next               

	loadn r6, #1
	storei r5, r6             ; abre a vizinha

	push r0                   
	push r1
	loadn r2, #8
	mod r0, r3, r2            
	div r1, r3, r2            
	call DrawCellXY           
	pop r1                    
	pop r0

	loadn r5, #cellNumber
	add r5, r5, r3
	loadi r5, r5              ; r5 = minas vizinhas da vizinha
	loadn r6, #0
	cmp r5, r6
	jne FF_next               ; se tem numreo apenas abre
	mov r2, r3
	call FsPush               ; se é igual a zero empilha pra expandir depois
FF_next:
	inc r7                    ; k++
	loadn r5, #9
	cmp r7, r5
	jne FF_k                  
	jmp FF_loop               
FF_end:
	pop r7
	pop r6
	pop r5
	pop r4
	pop r3
	pop r2
	pop r1
	pop r0
	rts

Delay:
    push r0
    push r1

    loadn r0, #0
    loadn r1, #1000
DelayLoop:
    inc r0
    cmp r0, r1
    jne DelayLoop

    pop r1
    pop r0
    rts

MusicMenu:
    push r0
    push r1
    push r2

    ; E5
    loadn r0, #1319
    loadn r1, #250
    loadn r2, #0
    sound r0, r1, r2

    ; G5
    loadn r0, #1568
    loadn r1, #250
    sound r0, r1, r2

    ; B5
    loadn r0, #1976
    loadn r1, #400
    sound r0, r1, r2

    ; G5
    loadn r0, #1568
    loadn r1, #250
    sound r0, r1, r2

    ; E5
    loadn r0, #1319
    loadn r1, #250
    sound r0, r1, r2

    ; D5
    loadn r0, #1175
    loadn r1, #400
    sound r0, r1, r2

    ; C5
    loadn r0, #1047
    loadn r1, #600
    sound r0, r1, r2

    pop r2
    pop r1
    pop r0
    rts

MusicVictory:
    push r0
    push r1
    push r2

    ; C5
    loadn r0, #1047
    loadn r1, #200
    loadn r2, #0
    sound r0, r1, r2

    ; E5
    loadn r0, #1319
    loadn r1, #200
    sound r0, r1, r2

    ; G5
    loadn r0, #1568
    loadn r1, #300
    sound r0, r1, r2

    ; C6
    loadn r0, #2093
    loadn r1, #400
    sound r0, r1, r2

    ; B5
    loadn r0, #1976
    loadn r1, #200
    sound r0, r1, r2

    ; C6
    loadn r0, #2093
    loadn r1, #600
    sound r0, r1, r2

    pop r2
    pop r1
    pop r0
    rts

MusicGameOver:
    push r0
    push r1
    push r2

    ; A5
    loadn r0, #1760
    loadn r1, #300
    loadn r2, #0
    sound r0, r1, r2

    ; F5
    loadn r0, #1397
    loadn r1, #300
    sound r0, r1, r2

    ; E5
    loadn r0, #1319
    loadn r1, #400
    sound r0, r1, r2

    ; D5
    loadn r0, #1175
    loadn r1, #400
    sound r0, r1, r2

    ; C5
    loadn r0, #1047
    loadn r1, #700
    sound r0, r1, r2

    pop r2
    pop r1
    pop r0
    rts