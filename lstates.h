/*
 * FILE
 *      lstates.h -- header file for lstates.c
 * NAME
 *      Copyright (C) 2019  Richard Romig
 * EMAIL
 *      rick.romig@gmail.com
 * DATE
 *      25 January 2019
 * DESCRIPTION:
 *      Header file for lstates.c
 *      Declares constants, global variables, enumberated types and functions
 *      that are common to both lloc and fnloc.
 *
 * This program is free software; you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation; either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License along
 * with this program. If not, see <https://www.gnu.org/licenses/>.
 *
 * 29 January 2019
*/

#ifndef LSTATES_H
#define LSTATES_H

/* Line states */
typedef enum { NewLine, NewLineNC, PosComment, CppComment,
               Comment, PosEndComment, EndComment, CompDir,
               LineOfCode, OpenBracket, CloseBracket1,
               CloseBracket2, PosEOL, InlineComment } STATETYPE;

/* State carried across lines of an enum or initializer list. */
typedef struct {
	int depth;
	int in_enum;
	int after_equal;
	STATETYPE comment;
	int quote;
	int escaped;
} LISTSTATE;

void mask_lists(char line[], LISTSTATE *list);

/* functions to determine line states */
STATETYPE next_new_line(char ch);
STATETYPE next_pos_comment(char ch);
STATETYPE next_cpp_comment(char ch);
STATETYPE next_comment(char ch);
STATETYPE next_pos_end_comment(char ch);
STATETYPE next_comp_dir(char ch);
STATETYPE next_line_of_code(char ch);
STATETYPE next_open_bracket(char ch);
STATETYPE next_close_bracket1(char ch);
STATETYPE next_close_bracket2(char ch);
STATETYPE next_pos_eol(char ch);
STATETYPE next_inline_comment(char ch);

void show_usage(char p_name[]);

#endif
