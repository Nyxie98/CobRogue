           identification division.
           program-id. rogue-game.

           data division.
           working-storage section.

           copy rl-keys.
           copy rl-def.
           copy rl-bool.

           01 cmd-out-bool                 pic 9 value 0.
           01 closing                      pic 9 value 0.                                    
           01 WS-Player.
               05 WS-PlayerPos-INT         pic 9(3) occurs 2 times.
               05 WS-UpdatePos-INT         pic 9(3) occurs 2 times.
               05 WS-PlayerHealth-INT      pic s9(3) value 24.
               05 WS-PlayerAtk-INT         pic 9(2) value 8.
           01 WS-Walls                     occurs 1024 times.
               05 WS-WallX-INT             pic 9(3).                    
               05 WS-WallY-INT             pic 9(3).  
           01 WS-MonsterCount              pic 9(4) value 0.
           01 WS-Monsters                  occurs 1024 times.
               05 WS-MonsterX-INT          pic 9(3).
               05 WS-MonsterY-INT          pic 9(3).
               05 WS-MonsterH-INT          pic s9(3).
               05 WS-MonsterD-INT          pic 9(2).
               05 WS-MonsterA-BOOL         pic 9 value 0.
           01 WS-Combat.
               05 WS-MonsterI-INT          pic 9(4) value 0.
               05 WS-InCombat-BOOL         pic 9 value 0.  
           01 WS-CMD-BOOL                  pic 9 value 0.
           01 WS-Index-INT                 pic 9(4) value 1.
           01 WS-Bndex-INT                 pic 9(4) value 1.
           01 WS-CX-INT                    pic 9(3) value 0.
           01 WS-CY-INT                    pic 9(3) value 0.
           01 WS-Scale-INT                 pic 9(3) value 16.
           01 WS-Scene.
               05 WS-SceneWidth            pic 9(3) value 32.
               05 WS-SceneHeight           pic 9(3) value 32.
               05 WS-SceneSize             pic 9(4) value 0.
           01 WS-PlayerHealth-String       pic x(24) value " ".
           01 WS-MonsterHealth-String      pic x(24) value " ".           

           procedure division.

           *> Initialisation
           call "SetTraceLogLevel" using
               by value rl-log-error end-call.
           call "InitWindow" using
               by value 800 600
               by reference "Logo" end-call.
           call "SetTargetFPS" using by value 60 end-call.

           set WS-PlayerPos-INT(1) to WS-Scale-INT.
           set WS-PlayerPos-INT(2) to WS-Scale-INT.

           perform init-data.
           perform init-scene.
           
           *> Game Loop
           perform until closing = rl-true
               call "WindowShouldClose" returning closing end-call
           
           *> Update
               if WS-InCombat-BOOL = rl-true then
                   perform update-combat
               else
                   perform handle-input                                 
               end-if

           *> Render
               perform render-scene

           end-perform.
           call "CloseWindow" end-call.
           stop run.

           init-data.
               multiply WS-SceneWidth by WS-SceneHeight 
                   giving WS-SceneSize.
               call "b_InitRandom".

           init-scene.
               *> Generate room
               set WS-CX-INT to 0.
               set WS-CY-INT to 0.
               set WS-Index-INT to 1.
               perform until WS-Index-INT > WS-SceneSize                        
                   if  WS-CX-INT = 0 or
                       WS-CX-INT = WS-SceneWidth - 1 or
                       WS-CY-INT = 0 or
                       WS-CY-INT = WS-SceneHeight - 1 then
                       
                       set WS-WallX-INT of WS-Walls(WS-Index-INT)
                           to WS-CX-INT                                 
                       set WS-WallY-INT of WS-Walls(WS-Index-INT)
                           to WS-CY-INT
                   end-if
                   
                   add 1 to WS-CX-INT
                   if WS-CX-INT = WS-SceneWidth then
                       add 1 to WS-CY-INT                               
                       set WS-CX-INT to 0
                   end-if

                   add 1 to WS-Index-INT
               end-perform.

               *> Generate Monsters
               call "b_RandomRange" using
                   by value 2 8                                        
                   returning WS-MonsterCount                 
               end-call.
               
               set WS-CX-INT to 0.
               set WS-CY-INT to 0.
               set WS-Index-INT to 1.
               perform until WS-Index-INT = WS-MonsterCount
                   call "b_RandomRange" using
                       by value 2 30
                       returning WS-CX-INT
                   end-call
                   call "b_RandomRange" using
                       by value 2 30
                       returning WS-CY-INT
                   end-call
                   set WS-MonsterX-INT of WS-Monsters(WS-Index-INT)
                       to WS-CX-INT
                   set WS-MonsterY-INT of WS-Monsters(WS-Index-INT)
                       to WS-CY-INT
                   call "b_RandomRange" using
                       by value 2 20
                       returning WS-CX-INT
                   end-call
                   call "b_RandomRange" using
                       by value 1 10
                       returning WS-CY-INT
                   end-call
                   set WS-MonsterH-INT of WS-Monsters(WS-Index-INT)
                       to WS-CX-INT
                   set WS-MonsterD-INT of WS-Monsters(WS-Index-INT)
                       to WS-CY-INT   
                   set WS-MonsterA-BOOL of WS-Monsters(WS-Index-INT)
                       to rl-true   
                   add 1 to WS-Index-INT                                     
               end-perform.

            handle-input.
                divide WS-PlayerPos-INT(1) by WS-Scale-INT
                    giving WS-UpdatePos-INT(1).
                divide WS-PlayerPos-INT(2) by WS-Scale-INT
                    giving WS-UpdatePos-INT(2).

                call "b_IsKeyPressed" using
                    by value rl-key-d
                    returning WS-CMD-BOOL end-call.
                if WS-CMD-BOOL = rl-true then
                    add 1 to WS-UpdatePos-INT(1)                        
                end-if.
                call "b_IsKeyPressed" using
                    by value rl-key-a
                    returning WS-CMD-BOOL end-call.
                if WS-CMD-BOOL = rl-true then
                    subtract 1 from WS-UpdatePos-INT(1)
                end-if.
                call "b_IsKeyPressed" using
                    by value rl-key-s
                    returning WS-CMD-BOOL end-call.
                if WS-CMD-BOOL = rl-true then
                    add 1 to WS-UpdatePos-INT(2)
                end-if.
                call "b_IsKeyPressed" using
                    by value rl-key-w
                    returning WS-CMD-BOOL end-call.
                if WS-CMD-BOOL = rl-true then
                    subtract 1 from WS-UpdatePos-INT(2)
                end-if.

                set WS-Index-INT to 1.
                set WS-CMD-BOOL to rl-false.
                perform until WS-Index-INT > WS-SceneSize
                    if WS-UpdatePos-INT(1) = 
                        WS-WallX-INT of WS-Walls(WS-Index-INT)
                    and WS-UpdatePos-INT(2) =
                        WS-WallY-INT of WS-Walls(WS-Index-INT) then
                        set WS-CMD-BOOL to rl-true                       
                    end-if
                    add 1 to WS-Index-INT                                
                end-perform.

                set WS-Index-INT to 1.
                perform until WS-Index-INT > WS-MonsterCount
                    if WS-UpdatePos-INT(1) =
                        WS-MonsterX-INT of WS-Monsters(WS-Index-INT)
                    and WS-UpdatePos-INT(2) =
                        WS-MonsterY-INT of WS-Monsters(WS-Index-INT)
                    and WS-MonsterA-BOOL of WS-Monsters(WS-Index-INT) = 
                        rl-true then
                        set WS-InCombat-BOOL to rl-true
                        set WS-MonsterI-INT to WS-Index-INT
                        set WS-CMD-BOOL to rl-true                       
                    end-if
                    add 1 to WS-Index-INT
                end-perform.

                set WS-Index-INT to 1.
                perform until WS-Index-INT > WS-MonsterCount
                    if WS-UpdatePos-INT(1) =
                        WS-MonsterX-INT of WS-Monsters(WS-Index-INT)
                    and WS-UpdatePos-INT(2) =
                        WS-MonsterY-INT of WS-Monsters(WS-Index-INT)
                    and WS-MonsterA-BOOL of WS-Monsters(WS-Index-INT) = 
                        rl-true then
                        set WS-InCombat-BOOL to rl-true
                        set WS-MonsterI-INT to WS-Index-INT
                        set WS-CMD-BOOL to rl-true                       
                    end-if
                    add 1 to WS-Index-INT
                end-perform.

               if WS-CMD-BOOL = rl-false then
                   multiply WS-UpdatePos-INT(1) by WS-Scale-INT
                       giving WS-CX-INT
                   multiply WS-UpdatePos-INT(2) by WS-Scale-INT
                       giving WS-CY-INT   
                   set WS-PlayerPos-INT(1) to WS-CX-INT       
                   set WS-PlayerPos-INT(2) to WS-CY-INT
               end-if.
           
           update-combat.
               call "b_IsKeyPressed" using
                   by value rl-key-space
                   returning WS-CMD-BOOL
               end-call.
               *> Handle damage
               if WS-CMD-BOOL = rl-true and 
                   WS-InCombat-BOOL = rl-true then
                   *> Roll for attack
                   call "b_RandomRange" using
                       by value 2 12
                       returning WS-CX-INT
                   end-call
                   call "b_RandomRange" using
                       by value 2 12
                       returning WS-CY-INT
                   end-call

                   *> Add attack stats
                   add WS-PlayerAtk-INT to WS-CX-INT
                   add WS-MonsterD-INT of WS-Monsters(WS-MonsterI-INT)
                       to WS-CY-INT

                   *> Player damages monster
                   if WS-CX-INT > WS-CY-INT then
                       subtract 2 from WS-MonsterH-INT 
                           of WS-Monsters(WS-MonsterI-INT)
                       display "Monster hit, it's health: "
                           WS-MonsterH-INT of 
                               WS-Monsters(WS-MonsterI-INT)
                   end-if

                   *> Monster damages player
                   if WS-CY-INT > WS-CX-INT then
                       subtract 2 from WS-PlayerHealth-INT
                       display "Player hit, health: " 
                           WS-PlayerHealth-INT
                   end-if

                   *> Draw
                   if WS-CX-INT = WS-CY-INT then
                       subtract 1 from WS-PlayerHealth-INT
                       subtract 1 from WS-MonsterH-INT
                           of WS-Monsters(WS-MonsterI-INT)
                       display "Draw, monster: "
                           WS-MonsterH-INT of 
                               WS-Monsters(WS-MonsterI-INT)
                       display "Draw, player: "                         
                           WS-PlayerHealth-INT
                   end-if
              
                   display "Attack with [SPACE]"
               end-if.

               *> Check if combat over
               if WS-MonsterH-INT of WS-Monsters(WS-MonsterI-INT)
                   < 1 then
                   set WS-MonsterA-BOOL 
                       of WS-Monsters(WS-MonsterI-INT) to rl-false              
                   set WS-InCombat-BOOL to rl-false    
                   display "Monster dead"                           
               end-if.

           render-scene.
               call "BeginDrawing" end-call.
    
               call "b_ClearBackground" using
                   by value 0 0 0 255 
               end-call.      

               *> Render Player                 
               call "b_DrawText" using
                   by reference "@"
                   by value WS-PlayerPos-INT(1)
                   WS-PlayerPos-INT(2)
                   WS-Scale-INT
                   255 0 0 255 
               end-call.                                          

                *> Render Walls
                set WS-Index-INT to 1.
                set WS-CX-INT to 0.
                set WS-CY-INT to 0.
                perform until WS-Index-INT > WS-SceneSize
                    multiply WS-WallX-INT of WS-Walls(WS-Index-INT)
                        by WS-Scale-INT giving WS-CX-INT
                    multiply WS-WallY-INT of WS-Walls(WS-Index-INT)
                        by WS-Scale-INT giving WS-CY-INT
                    call "b_DrawText" using
                        by reference "#"
                        by value WS-CX-INT WS-CY-INT WS-Scale-INT
                        255 255 255 255
                    end-call
                    add 1 to WS-Index-INT
                end-perform.

                *> Render Monsters
                set WS-Index-INT to 1.
                set WS-CX-INT to 0.
                set WS-CY-INT to 0.
                perform until WS-Index-INT > WS-MonsterCount
                    if WS-MonsterA-BOOL of WS-Monsters(WS-Index-INT)
                    = rl-true then
                        multiply WS-MonsterX-INT 
                            of WS-Monsters(WS-Index-INT)
                            by WS-Scale-INT giving WS-CX-INT
                        multiply WS-MonsterY-INT 
                            of WS-Monsters(WS-Index-INT)
                            by WS-Scale-INT giving WS-CY-INT
                        call "b_DrawText" using
                            by reference "A"
                            by value WS-CX-INT WS-CY-INT WS-Scale-INT
                            255 255 255 255
                        end-call                            
                    end-if
                    add 1 to WS-Index-INT
                end-perform.

               *> Render GUI
               string
                   "Health: " delimited by space
                   " " delimited by size
                   WS-PlayerHealth-INT
                   into WS-PlayerHealth-String                              
               end-string
               call "b_DrawText" using
                   by reference WS-PlayerHealth-String
                   by value 528 16 16
                   255 255 255 255
               end-call.

               string
                   "Monster: " delimited by space
                   " " delimited by size
                   WS-MonsterH-INT of WS-Monsters(WS-MonsterI-INT)
                   into WS-MonsterHealth-String
               end-string

               if WS-InCombat-BOOL = rl-false then
                   call "b_DrawText" using
                       by reference WS-MonsterHealth-String
                       by value 528 32 16
                       255 255 255 255
                   end-call
               else
                   call "b_DrawText" using
                       by reference WS-MonsterHealth-String
                       by value 528 32 16
                       255 120 120 255
                   end-call
               end-if.

               call "EndDrawing" end-call.
