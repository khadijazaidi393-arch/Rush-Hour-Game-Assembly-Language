include irvine32.inc
.stack 100h
.data
	message1 byte "Welcome to Rush Hour :)", 0
	message2 byte "Enter your name: ", 0
	nameUser byte 50 DUP(?)
	nameSize dword 49

	name1 byte "Name: ",0

	menu1 byte "1. Start a new game", 0
	menu2 byte "2. Continue the game", 0
	menu3 byte "3. View leaderboard", 0
	menu4 byte "4. Read the instructions", 0
	menu6 byte "5. Exit Game",0
	menu5 byte "--- MENU ---",0

	modes1 byte "1. Time Mode",0
	modes2 byte "2. Endless Mode", 0
	modes3 byte "--- MODES ---",0
	modeChoice byte ?

	taxis1 byte "--- TAXIS ---",0
	taxis2 byte "1. Red Taxi",0
	taxis3 byte "2. Yellow Taxi",0

	instructions1 byte "--- INSTRUCTIONS ---",0
	instructions2 byte "1. Use W/A/S/D for movement",0
	instructions3 byte "2. Use SPACE to pick and drop",0
	instructions4 byte "3. Colliding with obstacles deducts points :(",0
	instructions5 byte "   * -2 if red taxi",0
	instructions6 byte "   * -3 if yellow taxi",0
	instructions7 byte "4. Successfully dropping off results in +10 points!",0

	gameOver1 byte "--- GAME OVER ---",0
	gameOver2 byte "Final Score: ",0
	gameOver3 byte "Press 'M' to return to Menu :)",0
	
	errorPicked byte "Drop off first!", 0

	pauseMessage byte "--- PAUSED ---",0
    pausePrompt1 byte "1. Resume Game",0
	pausePrompt2 byte "2. Go to Menu", 0
	pausePrompt3 byte "3. Change Mode", 0
    pauseChoice byte ? 

	stats1 byte "Score: ",0
	stats2 byte "Timer: ", 0
	stats3 byte "Passenger Picked: ",0
	stats4 byte "Package Picked: ",0

	LEADERBOARD_ENTRY_SIZE = 54
	LEADERBOARD_COUNT = 10
	
	leaderboardData BYTE LEADERBOARD_ENTRY_SIZE * LEADERBOARD_COUNT DUP(?)
	leaderboardDefaultName BYTE "--- Empty ---", 0 
	leaderboardTitle BYTE "--- LEADERBOARD (Top 10) ---", 0
	leaderboardBack BYTE "Press 'M' to return to Menu.", 0
	leaderboardRankLabel BYTE "Rank", 0
	leaderboardScoreLabel BYTE "Score", 0
	leaderboardNameLabel BYTE "Name", 0

	choice byte ?
	playerColor byte ?

	movementC byte ?
	stuffPosX byte ?
	stuffPosY byte ?
	passengerCount byte 0
	packageCount byte 0
	score dword 0
	timer byte ?
	xPos byte 0
	yPos byte 0
	xPosExtra byte 0
	yPosExtra byte 0
	collisionDone byte 0
	pickedPass byte 0
	pickedPack byte 0

	boardArr byte 800 DUP(?)
	stuffArr byte 800 DUP(?)
	rows dword 20
	column dword 40
.code
	main PROC
		call Randomize
		call InitLeaderboardProc

		mov dl, 50
		mov dh, 15
		call Gotoxy
		mov edx, OFFSET message1
		call WriteString
		call crlf
		
		mov dl, 50
		mov dh, 16
		call Gotoxy
		mov edx, OFFSET message2
		call WriteString
		mov edx, OFFSET nameUser
		mov ecx, nameSize
		call ReadString
		
		menu:
			mov eax, 000Fh
			call SetTextColor
			call Clrscr
			Call MenuProc
			cmp choice, '1'
			je startNewGame

			cmp choice, '2'
			je boardContinue

			cmp choice, '3'
			je leaderboard

			cmp choice, '4'
			je instructions

			cmp choice, '5'
			je endprog
			jmp menu

			leaderboard:
				call leaderboardProc
				call ReadChar
				cmp al, 'm'
				je menu
				cmp al, 'M'
				je menu
				jmp leaderboard

			instructions:
				mov eax, 000Fh
				call SetTextColor
				call Clrscr
				call instructionsProc
				cmp choice, 'M'
				je menu
				cmp choice, 'm'
				je menu
				jmp instructions

			startNewGame:
				mov eax, 000Fh
				call SetTextColor
				call modesProc
				call Clrscr
				call taxisProc
				mov eax, 000Fh
				call SetTextColor

		boardShow:
			mov eax, 000Fh
			call SetTextColor
			call Clrscr
			call boardProc
			jmp Gameloop

		boardContinue:
			mov eax, 000Fh
			call SetTextColor
			call Clrscr
			call drawBlock
			call drawStuff
			call player

		Gameloop:
			cmp modeChoice, '2'
			je incrementor
			dec timer
			cmp timer, 0
			jle gameFinish
			jmp other
			incrementor:
				inc timer
			mov eax, 000Fh
			call SetTextColor
			
			other:
			call displayingStats
			
			call ReadChar
			mov movementC, al
			cmp movementC, 'w'
			je up

			cmp movementC, 's'
			je down
			cmp movementC, 'S'
			je down

			cmp movementC, 'a'
			je left
			cmp movementC, 'A'
			je left

			cmp movementC, 'd'
			je right
			cmp movementC, 'D'
			je right

			cmp movementC, 'r'
			je resetScreen
			cmp movementC, 'R'
			je resetScreen

			cmp movementC, ' '
			je pickAndDrop

			cmp movementC, 'p'
			je pauseGame
			cmp movementC, 'P'
			je pauseGame
			jmp endprog
			
			up:
				call moveUp
				jmp Gameloop

			down:
				call moveDown
				jmp Gameloop

			left:
				call moveLeft
				jmp Gameloop

			right:
				call moveRight
				jmp Gameloop

			pickAndDrop:
				call pickupProc
				jmp Gameloop

			pauseGame:
				call pauseScreen
				cmp pauseChoice, '1'
				je resumingGame
				cmp pauseChoice, '2'
				je menu
				jmp pauseGame

				resumingGame:
					mov eax, 000Fh
					call SetTextColor
					call Clrscr
					call drawBlock
					call drawStuff
					call player
					call displayingStats
					jmp Gameloop

			gameFinish:
				mov eax, 000Fh
				call SetTextColor
				call Clrscr
				call gameOver

				call saveLeaderboardProc

				mov timer, 91
				call ReadChar
				mov choice, al
				cmp choice, 'm'
				je menu
				jmp gameFinish

			resetScreen:
				call ClrScr
				mov esi, OFFSET boardArr
				mov edi, OFFSET stuffArr

				mov ecx, 800
				clearingArr:
					mov al, 0
					mov [esi], al
					mov [edi], al
					inc edi
					inc esi
					loop clearingArr

				mov pickedPack, 0
				mov pickedPass, 0
				mov xPos, 0
				mov yPos, 0
				mov score, 0
				mov timer, 91
				call boardProc
				jmp Gameloop

			endprog:
	main ENDP

	MenuProc PROC
		mov eax, 0FCh
		call SetTextColor

		mov ecx, 15  
		mov dh, 6 

		OuterLoop:
			push ecx
			mov ecx, 30
			mov dl, 25       
    
			InnerLoop:
				call Gotoxy            
				mov al, 219   
				call WriteChar   
    
				inc dl                  
				loop InnerLoop           

				inc dh           
				pop ecx                  
				loop OuterLoop   
				
		mov eax, 00CFh
		call SetTextColor
		
		mov ecx, 13
		mov dh, 7

		Outerloop2:
			push ecx
			mov ecx, 28
			mov dl, 26       
    
			InnerLoop2:
				call Gotoxy            
				mov al, 219   
				call WriteChar   
    
				inc dl                  
				loop InnerLoop2           

				inc dh           
				pop ecx                  
				loop OuterLoop2 
		mov eax, 00FCh
		call SetTextColor
		
		mov dh, 8
		mov dl, 33
		call Gotoxy
		mov edx, OFFSET menu5
		call WriteString

		mov dl, 28
		mov dh, 10
		call Gotoxy
		mov edx, OFFSET menu1
		call WriteString
		call crlf

		mov dl, 28
		mov dh, 11
		call Gotoxy
		mov edx, OFFSET menu2
		call WriteString
		call crlf

		mov dl, 28
		mov dh, 12
		call Gotoxy
		mov edx, OFFSET menu3
		call WriteString
		call crlf

		mov dl, 28
		mov dh, 13
		call Gotoxy
		mov edx, OFFSET menu4
		call WriteString
		call crlf

		mov dl, 28
		mov dh, 14
		call Gotoxy
		mov edx, OFFSET menu6
		call WriteString
		call crlf

		call ReadChar
		mov choice, al
		ret
	MenuProc ENDP

	modesProc PROC
		mov eax, 0FCh
		call SetTextColor

		mov ecx, 15  
		mov dh, 6 

		OuterLoop:
			push ecx
			mov ecx, 30
			mov dl, 25       
    
			InnerLoop:
				call Gotoxy            
				mov al, 219   
				call WriteChar   
    
				inc dl                  
				loop InnerLoop           

				inc dh           
				pop ecx                  
				loop OuterLoop   
				
		mov eax, 00CFh
		call SetTextColor
		
		mov ecx, 13
		mov dh, 7

		Outerloop2:
			push ecx
			mov ecx, 28
			mov dl, 26       
    
			InnerLoop2:
				call Gotoxy            
				mov al, 219   
				call WriteChar   
    
				inc dl                  
				loop InnerLoop2           

				inc dh           
				pop ecx                  
				loop OuterLoop2 
		mov eax, 00FCh
		call SetTextColor

		mov dh, 8
		mov dl, 33
		call Gotoxy
		mov edx, OFFSET modes3
		call WriteString

		mov dl, 28
		mov dh, 10
		call Gotoxy
		mov edx, OFFSET modes1
		call WriteString
		call crlf

		mov dl, 28
		mov dh, 11
		call Gotoxy
		mov edx, OFFSET modes2
		call WriteString
		call crlf

		call ReadChar
		mov choice, al
		mov modeChoice, al

		cmp modechoice, '1'
		je timedMode
		mov timer, 0
		ret
		timedMode:
			mov timer, 181
		ret
	modesProc ENDP

	taxisProc PROC
		mov eax, 0FCh
		call SetTextColor

		mov ecx, 15  
		mov dh, 6 

		OuterLoop:
			push ecx
			mov ecx, 30
			mov dl, 25       
    
			InnerLoop:
				call Gotoxy            
				mov al, 219   
				call WriteChar   
    
				inc dl                  
				loop InnerLoop           

				inc dh           
				pop ecx                  
				loop OuterLoop   
				
		mov eax, 00CFh
		call SetTextColor
		
		mov ecx, 13
		mov dh, 7

		Outerloop2:
			push ecx
			mov ecx, 28
			mov dl, 26       
    
			InnerLoop2:
				call Gotoxy            
				mov al, 219   
				call WriteChar   
    
				inc dl                  
				loop InnerLoop2           

				inc dh           
				pop ecx                  
				loop OuterLoop2 
		mov eax, 00FCh
		call SetTextColor
		
		mov dh, 8
		mov dl, 33
		call Gotoxy
		mov edx, OFFSET taxis1
		call WriteString

		mov dl, 28
		mov dh, 10
		call Gotoxy
		mov edx, OFFSET taxis2
		call WriteString
		call crlf

		mov dl, 28
		mov dh, 11
		call Gotoxy
		mov edx, OFFSET taxis3
		call WriteString
		call crlf

		call ReadChar
		mov choice, al
		mov playerColor, al
		ret
	taxisProc ENDP

	instructionsProc PROC
		mov eax, 0FCh
		call SetTextColor

		mov ecx, 15  
		mov dh, 6 

		OuterLoop:
			push ecx
			mov ecx, 60
			mov dl, 25       
    
			InnerLoop:
				call Gotoxy            
				mov al, 219   
				call WriteChar   
    
				inc dl                  
				loop InnerLoop           

				inc dh           
				pop ecx                  
				loop OuterLoop   
				
		mov eax, 00CFh
		call SetTextColor
		
		mov ecx, 13
		mov dh, 7

		Outerloop2:
			push ecx
			mov ecx, 58
			mov dl, 26       
    
			InnerLoop2:
				call Gotoxy            
				mov al, 219   
				call WriteChar   
    
				inc dl                  
				loop InnerLoop2           

				inc dh           
				pop ecx                  
				loop OuterLoop2 
		mov eax, 00FCh
		call SetTextColor
		
		mov dh, 8
		mov dl, 33
		call Gotoxy
		mov edx, OFFSET instructions1
		call WriteString

		mov dl, 28
		mov dh, 10
		call Gotoxy
		mov edx, OFFSET instructions2
		call WriteString
		call crlf

		mov dl, 28
		mov dh, 11
		call Gotoxy
		mov edx, OFFSET instructions3
		call WriteString
		call crlf

		mov dl, 28
		mov dh, 12
		call Gotoxy
		mov edx, OFFSET instructions4
		call WriteString
		call crlf

		mov dl, 28
		mov dh, 13
		call Gotoxy
		mov edx, OFFSET instructions5
		call WriteString
		call crlf

		mov dl, 28
		mov dh, 14
		call Gotoxy
		mov edx, OFFSET instructions6
		call WriteString
		call crlf

		mov dl, 28
		mov dh, 15
		call Gotoxy
		mov edx, OFFSET instructions7
		call WriteString
		call crlf

		call ReadChar
		mov choice, al
		ret
	instructionsProc ENDP

	gameOver PROC
		mov eax, 0FCh
		call SetTextColor

		mov ecx, 15  
		mov dh, 6 

		OuterLoop:
			push ecx
			mov ecx, 40
			mov dl, 25       
    
			InnerLoop:
				call Gotoxy            
				mov al, 219   
				call WriteChar   
    
				inc dl                  
				loop InnerLoop           

				inc dh           
				pop ecx                  
				loop OuterLoop   
				
		mov eax, 00CFh
		call SetTextColor
		
		mov ecx, 13
		mov dh, 7

		Outerloop2:
			push ecx
			mov ecx, 38
			mov dl, 26       
    
			InnerLoop2:
				call Gotoxy            
				mov al, 219   
				call WriteChar   
    
				inc dl                  
				loop InnerLoop2           

				inc dh           
				pop ecx                  
				loop OuterLoop2 
		mov eax, 00FCh
		call SetTextColor
		
		mov dh, 8
		mov dl, 33
		call Gotoxy
		mov edx, OFFSET gameOver1
		call WriteString

		mov dl, 28
		mov dh, 10
		call Gotoxy
		mov edx, OFFSET gameOver2
		call WriteString
		mov eax, score
		call WriteSignedNum

		mov dl, 28
		mov dh, 11
		call Gotoxy
		mov edx, OFFSET gameOver3
		call WriteString
		
		call ReadChar
		mov choice, al
	gameOver ENDP

	pauseScreen PROC
		mov eax, 0F4h
		call SetTextColor

		mov ecx, 15  
		mov dh, 7  

		OuterLoop:
			push ecx
			mov ecx, 30
			mov dl, 25       
    
			InnerLoop:
				call Gotoxy            
				mov al, 219   
				call WriteChar   
    
				inc dl                  
				loop InnerLoop           

				inc dh           
				pop ecx                  
				loop OuterLoop   
				
		mov eax, 004Fh
		call SetTextColor
		
		mov ecx, 13
		mov dh, 8

		Outerloop2:
			push ecx
			mov ecx, 28
			mov dl, 26       
    
			InnerLoop2:
				call Gotoxy            
				mov al, 219   
				call WriteChar   
    
				inc dl                  
				loop InnerLoop2           

				inc dh           
				pop ecx                  
				loop OuterLoop2 

		mov dh, 9
		mov dl, 33
		call Gotoxy
		mov eax, 00F4h
		call SetTextColor
		mov edx, OFFSET pauseMessage
		call WriteString

		mov dh, 11
		mov dl, 28
		call Gotoxy
		mov edx, OFFSET pausePrompt1
		call WriteString

		mov dh, 12
		mov dl, 28
		call Gotoxy
		mov edx, OFFSET pausePrompt2
		call WriteString

		mov dh, 13
		mov dl, 28
		call Gotoxy
		mov edx, OFFSET pausePrompt3
		call WriteString

		call ReadChar
		mov pauseChoice, al
		ret
	pauseScreen ENDP

	boardProc PROC
		call randomBoardProc
		call drawBlock
		call player
		call stuffRandom
		call drawStuff
		ret
	boardProc ENDP

	randomBoardProc PROC
		mov ecx, 800
		mov esi, OFFSET boardArr
		
		l1:
			mov eax, 4
			call RandomRange
			cmp al, 3
			je whiteb
			mov al, 1
			jmp looper

			whiteb:
				mov al, 0
				
			looper:
				mov [esi], al
				add esi, TYPE boardArr
				loop l1

		mov boardArr[0], 1
		mov boardArr[1], 1
		mov boardArr[26], 1
		mov boardArr[27], 1

		ret
	randomBoardProc ENDP

	drawBlock PROC
		mov ecx, rows
		mov esi, OFFSET boardArr
		l2:
			push ecx
			mov ecx, column
			l3:
				mov al, byte ptr [esi]
				cmp al, 0
				je whiteBlock

				mov eax, 000Fh
				jmp makingBlock

				whiteBlock:
					mov eax, 00F0h
				
				makingBlock:
					call SetTextColor

					mov al, 219
					call WriteChar
					;call WriteChar

					add esi, TYPE boardArr
					loop l3

					call crlf
				Pop ecx
				loop l2
		ret
	drawBlock ENDP

	player PROC
		mov al, playerColor
		cmp al, '1'
		je redColor
		mov eax, 00F6h
		jmp makingPlayer
		redColor:
			mov eax, 00F4h
		makingPlayer:
			call SetTextColor
			mov dl, yPos
			mov dh, xPos
			call Gotoxy
			mov al, 219
			call WriteChar
		ret
	player ENDP

	whiteBlock2 PROC
		mov eax, 000Fh
		call SetTextColor
		mov dl, yPos
		mov dh, xPos
		call Gotoxy
		mov al, 219
		call WriteChar
		;call WriteChar
		ret
	whiteBlock2 ENDP

	stuffRandom PROC
		mov ecx, 5
		mov esi, OFFSET stuffArr

		packageLoop:
			mov eax, 20
			call RandomRange
			mov stuffPosX, al
		
			mov eax, 40
			call RandomRange
			mov stuffPosY, al

			mov eax, 0
			mov al, stuffPosX
			mov ebx, column
			mul bl
			movzx ebx, stuffPosY
			add eax, ebx

			mov esi, OFFSET stuffArr
			mov edi, OFFSET boardArr
			add edi, eax
			add esi, eax
			mov al, byte ptr [edi]
			cmp al, 1
			jne overlapping1
			mov al, byte ptr [esi]
			cmp al, 0
			jne overlapping1
			mov al, 1    
			mov [esi], al 
			inc packageCount
			jmp looping1

			overlapping1:
				inc ecx
			looping1:
				loop packageLoop

		mov ecx, 5
		mov esi, OFFSET stuffArr

		passengerLoop:
			mov eax, 20
			call RandomRange
			mov stuffPosX, al
		
			mov eax, 40
			call RandomRange
			mov stuffPosY, al

			mov eax, 0
			mov al, stuffPosX
			mov ebx, column
			mul bl
			movzx ebx, stuffPosY
			add eax, ebx

			mov esi, OFFSET stuffArr
			mov edi, OFFSET boardArr
			add edi, eax
			add esi, eax
			mov bl, byte ptr [esi]
			cmp bl, 0
			jne overlapping
			mov bl, byte ptr [esi]
			cmp bl, 0
			jne overlapping

			mov al, 2    
			mov [esi], al 
			inc passengerCount

			jmp looping

			overlapping:
				inc ecx

			looping:
				loop passengerLoop
		ret
	stuffRandom ENDP

	drawStuff PROC
		mov ecx, rows
		mov esi, OFFSET stuffArr

		l4:
			push ecx
			mov ebx, ecx                        ;current row counter stored 
			mov ecx, column

			l5:
				mov edx, rows
				sub dl, bl 
				mov bl, dl

				mov edx, column
				sub dl, cl
				mov dh, bl

				call Gotoxy

				mov al, byte ptr [esi]
				cmp al, 1
				je magentaBlock
				cmp al, 2
				je lightBlueBlock
				cmp al, 3
				je dropoffBlock
				jmp endProg
				
				lightBlueBlock:
					mov eax, 00F9h
					jmp makingBlock
					
				magentaBlock:
					mov eax, 00F5h
					jmp makingBlock

				dropoffBlock:
					mov eax, 00F2h

				makingBlock:
					call SetTextColor
					mov al, 219
					call WriteChar
					
				endProg:
					add esi, TYPE stuffArr
					loop l5
					
			call crlf
			Pop ecx
			loop l4
		ret
	drawStuff ENDP

	moveUp PROC
		cmp xPos, 0
		jle endprog
		call collisionCheckUD
		cmp collisionDone, 1
		je endprog

		call whiteBlock2
		dec xPos

		call player
		endprog:
			mov collisionDone, 0
			ret
	moveUp ENDP

	moveDown PROC
		cmp xPos, 19
		jge endprog
		call collisionCheckUD
		cmp collisionDone, 1
		je endprog

		call whiteBlock2
		inc xPos
		call player
		endprog:
			mov collisionDone, 0
			ret
	moveDown ENDP

	moveRight PROC
		cmp yPos, 39
		jge endprog
		call collisionCheckLR
		cmp collisionDone, 1
		je endprog
		call whiteBlock2
		
		inc yPos
		
		call player
		endprog:
			mov collisionDone, 0
			ret
	moveRight ENDP

	moveLeft PROC
		cmp yPos, 0
		jle endprog
		call collisionCheckLR
		cmp collisionDone, 1
		je endprog
		
		call whiteBlock2
		dec yPos

		call player
		endprog:
			mov collisionDone, 0
			ret
	moveLeft ENDP

	collisionCheckLR PROC

		mov eax, 0
		mov al, xPos
		mov ebx, column
		mul bl
		mov esi, OFFSET boardArr
		mov edi, OFFSET stuffArr
		mov bl, yPos
		cmp movementC, 'a'
		je checkLeft
		cmp movementC, 'd' 
		je checkRight
		jmp noCollision

		checkLeft:
			dec bl
			jmp doCheck
        
		checkRight:
			inc bl
			jmp doCheck
        
		doCheck:
			add al,bl
			add esi,eax
			add edi, eax
			mov al,byte ptr [esi]
			cmp al,0
			je collisionBuilding
			mov al, byte ptr [edi]
			cmp al, 1
			je collision
			cmp al, 2
			je collision
			cmp al, 3
			je collision
			jmp noCollision

		collisionBuilding:
			mov eax, score
			cmp playerColor, 1
			je redTaxi
			sub eax, 3
			jmp scoreMoving
			redTaxi:
				sub eax, 2
			scoremoving:
				mov score, eax

		collision:
			mov collisionDone, 1

		noCollision:
			ret
	collisionCheckLR ENDP

	collisionCheckUD PROC
		mov eax, 0
		mov al, xPos
		mov ebx, column
		mov esi, OFFSET boardArr
		mov edi, OFFSET stuffArr
		
		cmp movementC, 's'
		je checkDown
		cmp movementC, 'w' 
		je checkUp
		jmp noCollisionUD

		checkDown:
			inc al 
			mul bl
			mov bl, yPos
			jmp doCheckUD
        
		checkUp:
			dec al 
			mul bl
			mov bl, yPos
			jmp doCheckUD
        
		doCheckUD:
			add al,bl
			add esi,eax
			add edi, eax
			mov al,byte ptr [esi]
			cmp al,0
			je collisionUDBuilding
			mov al, byte ptr [edi]
			cmp al, 1
			je collisionUD
			cmp al, 2
			je collisionUD
			cmp al, 3
			je collisionUD
			jmp noCollisionUD

		collisionUDBuilding:
			mov eax, score
			sub eax, 2
			mov score, eax

		collisionUD:
			mov collisionDone, 1

		noCollisionUD:
			ret
	collisionCheckUD ENDP

	pickupProc PROC
		cmp pickedPass, 1
		je checkDropoff
		cmp pickedPack, 1
		je checkDropoff
		
		call checkingForStuff
		jmp endproc

		checkDropoff:
			call dropoffChecking
		endproc:
			ret
	pickupProc ENDP

	checkingForStuff PROC
		mov collisionDone, 0
		mov eax, 0
		mov al, yPos
		cmp al, 0
		jle checkRight
		mov bl, xPos
		mov xPosExtra, bl
		dec al
		call checkingArray
		cmp collisionDone, 1
		je pickingSuccess

		checkRight:
			mov al, yPos
			cmp al, 19
			jge checkUp
			mov bl, xPos
			mov xPosExtra, bl
			inc al
			mov yPosExtra, al
			call checkingArray
			cmp collisionDone, 1
			je pickingSuccess

		checkUp:
			mov al, xPos
			cmp al, 0
			jle checkDown
			mov bl, yPos
			mov yPosExtra, bl
			dec al
			mov xPosExtra, al
			call checkingArray
			cmp collisionDone, 1
			je pickingSuccess

		checkDown:
			mov al, xPos
			cmp al, 19
			jge nthFound
			mov bl, yPos
			mov yPosExtra, bl
			inc al
			mov xPosExtra, al
			call checkingArray
			cmp collisionDone, 1
			je pickingSuccess

		nthFound:
			jmp endproc

		pickingSuccess:
			call makingDropoff
			mov eax, 0
			mov al, xPosExtra
			mov ebx, column
			mul bl
			mov ebx, 0
			mov bl, yPosExtra
			add al, bl

			mov esi, OFFSET stuffArr
			add esi, eax

			mov ebx, 0
			mov bl, byte ptr [esi]
			mov byte ptr [esi], 0

			cmp bl, 1
			je package
			cmp bl, 2
			je passenger

			package:
				mov pickedPack, 1
				jmp redrawScreen

			passenger:
				mov pickedPass, 1
				jmp redrawScreen


		RedrawScreen:
			call Clrscr
			call drawBlock
			call drawStuff
			call player
		endproc:
			ret
	checkingForStuff ENDP

	checkingArray PROC
		mov eax, 0
		mov al, xPosExtra
		mov ebx, column
		mul bl
		mov ebx, 0
		mov bl, yPosExtra
		add eax, ebx

		mov esi, OFFSET stuffArr
		add esi, eax
		mov al, byte ptr [esi]
		
		cmp al, 1
		je foundStuff
		cmp al, 2
		je foundStuff
		
		mov collisionDone, 0
		jmp endproc

		foundStuff:
			mov collisionDone, 1

		endproc:
			ret
	checkingArray ENDP

	dropoffChecking PROC
		mov collisionDone, 0
		mov eax, 0
		mov al, yPos
		cmp al, 0
		jle checkRight
		mov bl, xPos
		mov xPosExtra, bl
		dec al
		mov yPosExtra, al
		call checkingArrayDropoff
		cmp collisionDone, 1
		je droppingSuccess

		checkRight:
			mov al, yPos
			cmp al, 39
			jge checkUp
			mov bl, xPos
			mov xPosExtra, bl
			inc al
			mov yPosExtra, al
			call checkingArrayDropoff
			cmp collisionDone, 1
			je droppingSuccess

		checkUp:
			mov al, xPos
			cmp al, 0
			jle checkDown
			mov bl, yPos
			mov yPosExtra, bl
			dec al
			mov xPosExtra, al
			call checkingArrayDropoff
			cmp collisionDone, 1
			je droppingSuccess

		checkDown:
			mov al, xPos
			cmp al, 19
			jge nthFound
			mov bl, yPos
			mov yPosExtra, bl
			inc al
			mov xPosExtra, al
			call checkingArrayDropoff
			cmp collisionDone, 1
			je droppingSuccess

		nthFound:
			jmp endproc

		droppingSuccess:
			mov eax, 0
			mov al, xPosExtra
			mov ebx, column
			mul bl
			mov ebx, 0
			mov bl, yPosExtra
			add al, bl

			mov esi, OFFSET stuffArr
			add esi, eax

			mov ebx, 0
			mov byte ptr [esi], 0
			mov pickedPack, 0
			mov pickedPass, 0
			mov eax, score
			add eax, 10
			mov score, eax
			jmp redrawScreen


		RedrawScreen:
			call Clrscr
			call drawBlock
			call drawStuff
			call player
		endproc:
			ret
	dropoffChecking ENDP

	checkingArrayDropoff PROC
		mov eax, 0
		mov al, xPosExtra
		mov ebx, column
		mul bl
		mov ebx, 0
		mov bl, yPosExtra
		add eax, ebx

		mov esi, OFFSET stuffArr
		add esi, eax
		mov al, byte ptr [esi]
		
		cmp al, 3
		je foundDropoff
		
		mov collisionDone, 0
		jmp endproc

		foundDropoff:
			mov collisionDone, 1

		endproc:
			ret
	checkingArrayDropoff ENDP

	makingDropoff PROC
		mov esi, OFFSET stuffArr
		mov ecx, 5
		
		dropoffLoop:
			mov eax, 20
			call RandomRange
			mov stuffPosX, al
		
			mov eax, 40
			call RandomRange
			mov stuffPosY, al
			mov ebx, column

			mov eax, 0
			mov al, stuffPosX
			mul bl
			add al, stuffPosY

			mov esi, OFFSET stuffArr
			add esi, eax

			mov al, byte ptr [esi]
			cmp al, 1
			je collision
			cmp al, 2
			je collision

			mov al, 3
			mov [esi], al
			mov ecx, 1
			jmp looping

			collision:
				inc ecx

			looping:
				inc esi
				loop dropoffLoop

		ret
	makingDropoff ENDP

	displayingStats PROC
		mov dl, 0
		mov dh, 22
		call Gotoxy
		mov edx, OFFSET stats1
		call WriteString
		mov eax, score
		call WriteSignedNum
		
		mov dl, 0
		mov dh, 23
		call Gotoxy
		mov edx, OFFSET stats2
		call WriteString
		mov eax, 0
		mov al, timer
		call WriteDec

		mov dl, 0
		mov dh, 24
		call Gotoxy
		mov edx, OFFSET stats3
		call WriteString
		mov eax, 0
		mov al, pickedPass
		call WriteDec

		mov dl, 0
		mov dh, 25
		call Gotoxy
		mov edx, OFFSET stats4
		call WriteString
		mov eax, 0
		mov al, pickedPack
		call WriteDec

		mov dh, 0
		mov dl, 50
		call Gotoxy
		mov edx, OFFSET name1
		call WriteString
		mov edx, OFFSET nameUser
		call WriteString
		ret
	displayingStats ENDP

	WriteSignedNum PROC
		cmp eax, 0
		jge printPos

		mov ebx, eax
		mov al, '-'    
		call WriteChar 
		mov eax, ebx
		not eax
		add eax, 1
		printPos:
			call WriteDec
		ret
	WriteSignedNum ENDP
	
	InitLeaderboardProc PROC
		mov esi, OFFSET leaderboardData
		mov ecx, 10
	
	L1:
		push ecx
		
		push esi
		mov edi, esi
		mov ecx, LEADERBOARD_ENTRY_SIZE 
		mov al, 0
		pop esi
		
		mov edi, esi 
		mov edx, OFFSET leaderboardDefaultName
		mov ecx, 50
		
		push esi
		mov esi, edx
		
		LdNameCopy:
			mov al, [esi]
			mov [edi], al
			inc esi
			inc edi
			cmp al, 0
			je LdNameDone 
			loop LdNameCopy
			
		LdNameDone:
			pop esi
			
		add esi, LEADERBOARD_ENTRY_SIZE
		pop ecx
		loop L1
		
		ret
	InitLeaderboardProc ENDP


	saveLeaderboardProc PROC
		mov esi, OFFSET leaderboardData
		mov ecx, 10
		mov ebx, score 
	
		CheckScoreLoop:
			cmp ebx, DWORD PTR [esi + 50]
			jg Qualified
		
			add esi, LEADERBOARD_ENTRY_SIZE
			loop CheckScoreLoop
			jmp NotQualified 
		
		Qualified:
			mov ebp, ecx 
			sub ebp, 1 					
			mov edx, ebp
		
			mov edi, OFFSET leaderboardData
			add edi, LEADERBOARD_ENTRY_SIZE * 9 
			mov esi, edi
			sub esi, LEADERBOARD_ENTRY_SIZE 
		
			ShiftLoop:
				cmp edx, 0
				jle ShiftDone
			
				push edx ; Save shift count
				push edi ; Save destination address
				push esi ; Save source address
			
				mov ecx, LEADERBOARD_ENTRY_SIZE 
			
				pop esi 
				pop edi
				pop edx 
			
				sub esi, LEADERBOARD_ENTRY_SIZE 
				sub edi, LEADERBOARD_ENTRY_SIZE 
				dec edx
				jmp ShiftLoop
			
			ShiftDone:
		
		
			push esi
			mov edi, esi
			mov ecx, 50
			mov al, 0
			rep stosb
			pop esi
		
			push esi
			mov esi, edx ; Set ESI to source (nameUser)
		
			mov ecx, 50
			CopyNameLoop:
				mov al, [esi]
				mov [edi], al
				inc esi
				inc edi
				cmp al, 0
				je NameCopied
				loop CopyNameLoop

			NameCopied:
				pop esi 
		
			mov DWORD PTR [esi + 50], ebx
		
		NotQualified:
			ret
	saveLeaderboardProc ENDP

	leaderboardProc PROC
		mov eax, 00FCh ; White on Blue
		call SetTextColor
		call Clrscr
	
		mov dl, 50
		mov dh, 3
		call Gotoxy
		mov edx, OFFSET leaderboardTitle
		call WriteString
	
		mov eax, 00F6h ; Yellow on Blue
		call SetTextColor
	
		mov dl, 10 ; Rank column (Moved left)
		mov dh, 5
		call Gotoxy
		mov edx, OFFSET leaderboardRankLabel
		call WriteString
	
		mov dl, 30
		mov dh, 5
		call Gotoxy
		mov edx, OFFSET leaderboardScoreLabel
		call WriteString
	
		mov dl, 50 
		mov dh, 5
		call Gotoxy
		mov edx, OFFSET leaderboardNameLabel
		call WriteString
	
		mov esi, OFFSET leaderboardData
		mov ecx, LEADERBOARD_COUNT ; 10 entries
		mov ebx, 0 
		mov dh, 7 
	
		L10:
			push ecx
		
			mov eax, 00F0h 
			call SetTextColor
		
			mov dl, 10 
			inc ebx
			call Gotoxy
			mov eax, ebx
			call WriteDec
		
			mov dl, 30
			call Gotoxy
			mov eax, DWORD PTR [esi + 50]
			call WriteSignedNum
		
			mov dl, 50
			call Gotoxy
			mov al, dh
			mov edx, esi
			call WriteString 

			add esi, LEADERBOARD_ENTRY_SIZE
			mov dh, al
			inc dh 
			pop ecx
			loop L10
		
		mov eax, 00FCh
		call SetTextColor
		mov dl, 30
		add dh, 2
		call Gotoxy
		mov edx, OFFSET leaderboardBack
		call WriteString
	
		ret
	leaderboardProc ENDP
END main