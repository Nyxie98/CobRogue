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
           01 WS-Walls                     occurs 1024 times.
               05 WS-WallX-INT             pic 9(3).                    
               05 WS-WallY-INT             pic 9(3).  
           01 WS-CMD-BOOL                  pic 9 value 0.
           01 WS-Index-INT                 pic 9(4) value 1.
           01 WS-CX-INT                    pic 9(3) value 0.
           01 WS-CY-INT                    pic 9(3) value 0.
           01 WS-Scale-INT                 pic 9(3) value 16.
           01 WS-Scene.
               05 WS-SceneWidth            pic 9(3) value 32.
               05 WS-SceneHeight           pic 9(3) value 32.
               05 WS-SceneSize             pic 9(4) value 0.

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
               perform handle-input

           *> Render
               perform render-scene

           end-perform.
           call "CloseWindow" end-call.
           stop run.

           init-data.
               multiply WS-SceneWidth by WS-SceneHeight 
                   giving WS-SceneSize.

           init-scene.
               set WS-CX-INT to 0.
               set WS-CY-INT to 0.
               set WS-Index-INT to 0.
               perform until WS-Index-INT = WS-SceneSize                        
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

               set WS-Index-INT to 0.
               set WS-CMD-BOOL to rl-false.
               perform until WS-Index-INT = WS-SceneSize
                   if WS-UpdatePos-INT(1) = 
                       WS-WallX-INT of WS-Walls(WS-Index-INT)
                   and WS-UpdatePos-INT(2) =
                       WS-WallY-INT of WS-Walls(WS-Index-INT) then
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
           
           render-scene.
               call "BeginDrawing" end-call.
    
               call "b_ClearBackground" using
                   by value 0 0 0 255 end-call.                       
               call "b_DrawRectangle" using
                   by value WS-PlayerPos-INT(1) 
                   WS-PlayerPos-INT(2)
                   WS-Scale-INT WS-Scale-INT
                   255 0 0 255 end-call.

               set WS-Index-INT to 1.
               perform until WS-Index-INT = WS-SceneSize
                   multiply WS-WallX-INT of WS-Walls(WS-Index-INT)
                       by WS-Scale-INT giving WS-CX-INT
                   multiply WS-WallY-INT of WS-Walls(WS-Index-INT)
                       by WS-Scale-INT giving WS-CY-INT
                   call "b_DrawRectangle" using
                       by value
                       WS-CX-INT
                       WS-CY-INT           
                       WS-Scale-INT WS-Scale-INT
                       255 255 255 255 
                   end-call
                   add 1 to WS-Index-INT
               end-perform.

               call "EndDrawing" end-call.
