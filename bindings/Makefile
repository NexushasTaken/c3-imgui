IMGUI_PATH = imgui
INCLUDE = -I$(IMGUI_PATH)
CXXFLAGS = -fPIC -Wall $(INCLUDE)

.PHONY: clean all

build/libimgui.a: build/dcimgui.o build/imgui.o build/imgui_demo.o build/imgui_draw.o build/imgui_tables.o build/imgui_widgets.o
	ar rcs $@ $^

build/dcimgui.o: dcimgui.cpp
	mkdir -p build
	g++ $(CXXFLAGS) -c -o $@ $^

build/imgui.o: $(IMGUI_PATH)/imgui.cpp
	mkdir -p build
	g++ $(CXXFLAGS) -c -o $@ $^

build/imgui_demo.o: $(IMGUI_PATH)/imgui_demo.cpp
	mkdir -p build
	g++ $(CXXFLAGS) -c -o $@ $^

build/imgui_draw.o: $(IMGUI_PATH)/imgui_draw.cpp
	mkdir -p build
	g++ $(CXXFLAGS) -c -o $@ $^

build/imgui_tables.o: $(IMGUI_PATH)/imgui_tables.cpp
	mkdir -p build
	g++ $(CXXFLAGS) -c -o $@ $^

build/imgui_widgets.o: $(IMGUI_PATH)/imgui_widgets.cpp
	mkdir -p build
	g++ $(CXXFLAGS) -c -o $@ $^

clean:
	rm -rf build
