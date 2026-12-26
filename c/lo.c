// David Ferrone, Dec 26 2026
#include <stdio.h>
#include <stdlib.h>
#include <stdbool.h>
#include <string.h>
#include <ctype.h> 
#include <time.h>
#define SIZE 5

void click(int, int, int[SIZE][SIZE]);

void blank(int a[SIZE][SIZE]) {
  for (int i = 0; i < SIZE; i++)
    for (int j = 0; j < SIZE; j++)
      a[i][j] = 0;
}

void reset_board(int lvl, char *games[SIZE*SIZE], int a[SIZE][SIZE]) {
  blank(a);
  int row[lvl] = {};
  int col[lvl] = {};
  int rlen = 0;
  char s[strlen(games[lvl])+1];
  strcpy(s, games[lvl]);
  char *token = strtok(s, "()");
  int r,c;
  while (token != NULL) {
    if (strlen(token) > 1) {
      sscanf(token, "%d,%d", &r, &c);
      row[rlen] = r;
      col[rlen++] = c;
    }
    token = strtok(NULL, "()");
  }
  for (int k = 0; k < lvl; k++) {
    int i = row[k];
    int j = col[k];
    click(i, j, a);
  }
}

void display_solution(int lvl, char *games[SIZE*SIZE]) {
  printf("%s\n", games[lvl]);
}

void init_board(int lvl, int *games_len, char *games[SIZE*SIZE], int a[SIZE][SIZE]) {
  blank(a);
  int init_x[SIZE*SIZE] = {};
  int init_y[SIZE*SIZE] = {};
  int init_len = 0;
  for (int l = 1; l <= lvl; l++) {
    int i, j;
    if (init_len == 0) {
      i = rand() % SIZE;
      j = rand() % SIZE;
    } else {
      while (1) {
	i = rand() % SIZE;
	j = rand() % SIZE;
	int cnt = 0;
	for (int k = 0; k < init_len; k++) {
	  int x = init_x[k];
	  int y = init_y[k];
	  if (i == x && j == y) {
	    cnt++;
	    break;
	  }
	}
	if (cnt == 0) break;
      }
    }
    click(i, j, a);
    init_x[init_len] = i;
    init_y[init_len++] = j;
  }
  if (*games_len != lvl) (*games_len)++;
  games[*games_len] = malloc(50);
  games[*games_len][0] = '\0';
  for (int i = 0; i < init_len; i++) {
    char *buff = malloc(6);
    sprintf(buff, "(%d,%d)", init_x[i], init_y[i]);
    strcat(games[*games_len], buff);
  }
}

bool check_win(int a[SIZE][SIZE]) {
  int sum = 0;
  for (int i = 0; i < SIZE; i++)
    for (int j = 0; j < SIZE; j++)
      sum += a[i][j];
  return (sum == 0);
}

void display(int lvl, int turn, int a[SIZE][SIZE]) {
  for (int i = 0; i < SIZE; i++) {
    printf("\t\t");
    for (int j = 0; j < SIZE; j++) {
      if (a[i][j] == 1) {
	printf("[*] ");
      } else {
	printf("[ ] ");
      }
    }
    printf("\n");
  }
  printf("\n\n\tLevel: %d\tTurn: %d\n\n", lvl, turn);
}

void toggle(int i, int j, int a[SIZE][SIZE]) {
  if (i < 0 || j < 0 || i >= SIZE || j >= SIZE) return;
  a[i][j] = (a[i][j] == 0) ? 1 : 0;
}

void click(int i, int j, int a[SIZE][SIZE]) {
  toggle(i,j,a);
  toggle(i,j+1,a);
  toggle(i,j-1,a);
  toggle(i+1,j,a);
  toggle(i-1,j,a);
}

bool input(int x, int y, int *turn, int a[SIZE][SIZE]) {
  if (x <= 0 || y <= 0 || x > SIZE || y > SIZE) {
    printf("Out of bounds, or malformed input, try again.\n");
  } else {
    click(x-1,y-1,a);
    (*turn)++;
  }
  return check_win(a);
}

int main() {
  srand(time(NULL));
  int A[SIZE][SIZE] = {};
  char *games[SIZE*SIZE] = {};
  int games_len = 0;
  int lvl = 0;

  while (1) {
    lvl++;
    init_board(lvl, &games_len, games, A);
    int turn = 0;
    printf("Enter N for a new game, R to reset, or S to show the solution.\n");
    while (1) {
      display(lvl, turn, A);
      char *buff = malloc(50);
      printf(" Enter Coordinates (row col): ");
      fgets(buff, 50, stdin);
      int x,y;
      if (isdigit(buff[0])) {
	sscanf(buff, "%d %d", &x, &y);
	if (input(x, y, &turn, A)) {
	  printf("\tYou won!\n");
	  printf("------------------------------------\n");
	  break;
	  printf("\n");
	}
      } else {
	if (strlen(buff) > 2) {
	  printf("Please enter one letter only.\n");
	} else {
	  if (buff[0] == 'R' || buff[0] == 'r') {
	    reset_board(lvl, games, A);
	  } else if (buff[0] == 'N' || buff[0] == 'n') {
	    init_board(lvl, &games_len, games, A);
	  } else if (buff[0] == 'S' || buff[0] == 's') {
	    display_solution(lvl, games);
	  }
	  continue;
	}
      }
    }
  }
}

