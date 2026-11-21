ASM = nasm
LD = ld

OBJDIR = obj

SOURCES = main.asm frontend.asm solver.asm backtracking.asm debugprint.asm
OBJECTS = $(OBJDIR)/main.o $(OBJDIR)/frontend.o $(OBJDIR)/solver.o $(OBJDIR)/backtracking.o $(OBJDIR)/debugprint.o

sudoku: $(OBJECTS)
	$(LD) $(OBJECTS) -o sudoku

$(OBJDIR)/%.o: %.asm | $(OBJDIR)
	$(ASM) -f elf64 $< -o $@

$(OBJDIR):
	mkdir -p $(OBJDIR)

clean:
	rm -f $(OBJECTS) sudoku