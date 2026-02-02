# FreeBASIC Programmer's Monitor

The program *FreeBASIC Programmer's Monitor* (*FBPM*) is designed to simplify the
development of single-source-file programs and can be helpful for learning
the FreeBASIC programming language. It provides quick switching between the modes
of source code editing, compiling, and executing the produced program.

The author of the *FBPM* program is *Ihar S. Areshchankau*, *robursw@gmail.com*

This program is free software: you can redistribute it and/or modify it under
the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License,
or (at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.
See the GNU General Public License for more details.

## Supported Operating Systems

The program *FBPM* has been tested on the following operating systems:
- *Microsoft Windows 10 (32-bit and 64-bit)*,
- *Microsoft Windows NT 4.0*,
- *Debian GNU/Linux 7 32-bit*.

## How It Works

Upon the first launch of the program *FBPM*, you need to set the paths
to your preferred text editor, the installed FreeBASIC compiler, and the
existing working directory. After that, you can create a new source file
in the working directory or select an existing one. You can then edit
the source text, compile it, and test the functionality of the built program.

## User Interface

The program *FBPM* features a text user interface with a numbered menu.
Both the menu items and the interface messages can be easily translated
into the user's native language. To do this, simply create a text file
named *fbpm.lng* using *fbpm_en.lng* as template, and place it in the
program's directory.

## Compilation, Installation, and Usage

To build the executable file for the *FBPM* program from the source code,
you just need to run the following command:

```
fbc fbpm.bas
```
On the *Linux* operating system, you may need to install the *build-essential*
package, which contains development tools, as well as the *libncurses5-dev*
library, which is used to implement a text user interface in programs.

Installing the *FBPM* program consists of copying the *fbpm* executable file into
one of the directories listed in the *PATH* environment variable, which specifies
the paths for locating executable files.

To run the *FBPM* program, simply enter the name of the executable file, *fbpm*,
in the command line, or create a shortcut for this purpose on the graphical desktop.

## Settings

The *FBPM* program stores its settings in a text file named *.fbpm*,
which is located in the user's home directory. In *POSIX*-compatible operating
systems, the path to this directory can be found in the *HOME* environment
variable, while for *Microsoft Windows* systems, it's found in the *UserProfile*
environment variable.

## Note

To use the *FreeBASIC* compiler on *GNU/Linux* operating systems, you need
to install the *libncurses5-dev* package for developing programs with
a text user interface, as well as the *libX11-dev*, *libXext-dev*, *libXpm-dev*,
*libXrandr-dev*, and *libXrender-dev* packages for developing programs that
utilize the graphical features of the language.
