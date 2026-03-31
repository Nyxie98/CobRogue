main: main.cbl
	cobc -x main.cbl raylib.c -O3 -Lraylib -lraylib -Iraylib \
		-Q "-framework CoreVideo" -Q "-framework IOKit" -Q "-framework Cocoa" \
		-Q "-framework GLUT" -Q "-framework OpenGL" \
		-lc -lm
