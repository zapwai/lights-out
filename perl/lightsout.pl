#!/usr/bin/env perl
use v5.38;
use strict;
use warnings;

package MyGame;
our $SIZE = 5;
our @A;
our @games;
our $lvl = 1;

sub blank() {
    for my $i (0..$SIZE-1) {
	for my $j (0 .. $SIZE - 1) {
	    $A[$i][$j] = 0;
	}
    }
}

sub reset_board($self, $lvl) {
    blank();
    my @init = @{$games[$lvl-1]};
    for (0 .. $lvl - 1) {
	my $i = $init[$_][0];
	my $j = $init[$_][1];
	click($self, $i, $j, \@A);
    }
}

sub display_solution($self, $lvl) {
    my @init = @{$games[$lvl-1]};
    for (0 .. $lvl - 1) {
	my $i = $init[$_][0];
	my $j = $init[$_][1];
	say "(".($j+1).", ".($i+1).")";
    }
}

sub init_board($self, $lvl) {
    blank();
    my @init;
    for (1 .. $lvl) {
	my ($i, $j);
	if (@init == 0) {
	    $i = int $SIZE*rand;
	    $j = int $SIZE*rand;
	} else {
	    while (1) {
		$i = int $SIZE*rand;
		$j = int $SIZE*rand;
		my $cnt = 0;
		for my $k (0 .. $#init) {
		    my @a = @{$init[$k]};
		    if ($i == $a[0] && $j == $a[1]) {
			$cnt++;
			last;
		    }
		}
		last if ($cnt == 0);
	    }
	}
	click($self, $i, $j, \@A);
	push @init, [$i, $j];
    }
    pop @games if (scalar @games == $lvl);
    push @games, \@init;
}

sub check_win($self) {
    my $sum = 0;
    for my $i (0..$SIZE-1) {
	for my $j (0 .. $SIZE - 1) {
	    $sum += $A[$i][$j];
	}
    }
    return ($sum == 0);
}

sub toggle($i, $j, $a) {
    return if ($i < 0 || $j < 0 || $i >= $SIZE || $j >= $SIZE);
    $$a[$i][$j] = ($$a[$i][$j] == 0) ? 1 : 0;
}

sub click($self, $i, $j, $a) {
    toggle($i,$j,$a);
    toggle($i,$j+1,$a);
    toggle($i,$j-1,$a);
    toggle($i+1,$j,$a);
    toggle($i-1,$j,$a);
}

package MyFrame;
use Wx qw(:brush :pen wxID_EXIT);
use base qw(Wx::Frame);
use Wx::Event qw(EVT_PAINT EVT_LEFT_DOWN EVT_MENU);

my $SIDE = 80;

sub new {
    my ($class, @args) = @_;
    my $self = $class->SUPER::new(@args);

    # Initialize game board and lvl
    MyGame->init_board($lvl);
    $self->{turn} = 0;

    # Menu
    my $menubar = Wx::MenuBar->new();
    my $game_menu = Wx::Menu->new();
    $game_menu->Append(1001, "New Game\tCtrl+N");
    $game_menu->AppendSeparator();
    $game_menu->Append(1002, "Reset Game\tCtrl+R");
    $game_menu->AppendSeparator();
    $game_menu->Append(1003, "Show Solution\tCtrl+S");
    $game_menu->AppendSeparator();
    $game_menu->Append(wxID_EXIT, "Exit\tCtrl+Q");

    $menubar->Append($game_menu, "Game");
    $self->SetMenuBar($menubar);
    EVT_MENU($self, 1001, \&new_game);
    EVT_MENU($self, 1002, \&reset);
    EVT_MENU($self, 1003, \&solution);
    EVT_MENU($self, wxID_EXIT, \&on_exit);
    
    # Create panel
    my $panel = Wx::Panel->new($self, -1, [0,0], [300,300]);
    $self->{panel} = $panel;
    
    drawboard($self);

    # Mouse click event
    EVT_LEFT_DOWN($panel, sub {
		      my ($panel, $event) = @_;
		      my $x = $event->GetX();
		      my $y = $event->GetY();
		      click($self, $x, $y);
		  });

    return $self;
}

sub new_game {
    my ($self, $event) = @_;
    $self->{turns} = 0;
    MyGame->init_board($lvl);
    $self->{panel}->Refresh();
}

sub on_exit {
    my ($self, $event) = @_;
    $self->Close();
}

sub solution {
    MyGame->display_solution($lvl);
}

sub reset {
    my ($self, $event) = @_;
    $self->{turn} = 0;
    MyGame->reset_board($lvl);
    $self->{panel}->Refresh();
}

sub click($self, $x, $y) {
    $self->{turn}++;
    $x = int(($x - 10)/$SIDE);
    $y = int(($y - 10)/$SIDE);
    return if ($x >= $SIZE || $y >= $SIZE);
    MyGame->click($x, $y, \@A);
    drawboard($self);
    if (MyGame->check_win() == 1) {	# game won
	say "You Won! (level $lvl, $self->{turn} turns)";
	$lvl++;
	$self->{turn} = 0;
	MyGame->init_board($lvl);
    }
}

sub drawboard($self) {
    my $panel = $self->{panel};
    EVT_PAINT($panel, sub {
		  my ($panel, $event) = @_;
		  my $dc = Wx::PaintDC->new($panel);
		  $dc->SetBrush(Wx::Brush->new(Wx::Colour->new(46,125,50), wxSOLID));
		  $dc->SetPen(Wx::Pen->new(Wx::Colour->new(0,0,0), 5, wxSOLID));
		  for my $i (0 .. $SIZE-1) {
		      for my $j (0 .. $SIZE-1) {
			  next unless ($A[$i][$j] == 1);
			  $dc->DrawRectangle(10 + $SIDE*$i, 10 + $SIDE*$j, $SIDE, $SIDE);
		      }
		  }
		  $dc->SetBrush(Wx::Brush->new(Wx::Colour->new(46,46,0), wxSOLID));
		  for my $i (0 .. $SIZE-1) {
		      for my $j (0 .. $SIZE-1) {
			  next unless ($A[$i][$j] == 0);
			  $dc->DrawRectangle(10 + $SIDE*$i, 10 + $SIDE*$j, $SIDE, $SIDE);
		      }
		  }

		  $dc->SetTextForeground(Wx::Colour->new(255,255,255));
		  $dc->DrawText("Turn: $self->{turn}", 10, 20+$SIZE*$SIDE);
		  $dc->DrawText("Level: $lvl", ($SIZE-1)*$SIDE, 20+$SIZE*$SIDE);
	      });
    $panel->Refresh();
}

package MyApp;
use base 'Wx::App';

sub OnInit {
    my $self = shift;
    my $frame = MyFrame->new(
	undef,
	-1,
	'Lights Out!',
	[-1,-1],
	[420,475],
    );
    $frame->Show(1);
    return 1;
}

package main;
MyApp->new->MainLoop;
