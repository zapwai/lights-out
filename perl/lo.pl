# David Ferrone, Dec 24 2026
use v5.38;
my $SIZE = 5;
my @A;
my @games;# coordinates used to setup each game
my $lvl = 0;

sub blank() {
    for my $i (0..$SIZE-1) {
	for my $j (0 .. $SIZE - 1) {
	    $A[$i][$j] = 0;
	}
    }
}

sub reset_board($lvl) {
    blank();
    my @init = @{$games[$lvl-1]};
    for (0 .. $lvl - 1) {
	my $i = $init[$_][0];
	my $j = $init[$_][1];
	click($i,$j,\@A);
    }
}

sub display_solution($lvl) {
    my @init = @{$games[$lvl-1]};
    for (0 .. $lvl - 1) {
	my $i = $init[$_][0];
	my $j = $init[$_][1];
	#	click($i,$j,\@A);
	say "($i, $j)";
    }
}

sub init_board($lvl) {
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
	click($i,$j,\@A);
	push @init, [$i, $j];
    }
    pop @games if (scalar @games == $lvl);
    push @games, \@init;
}

sub check_win() {
    my $sum = 0;
    for my $i (0..$SIZE-1) {
	for my $j (0 .. $SIZE - 1) {
	    $sum += $A[$i][$j];
	}
    }
    return ($sum == 0);
}

sub display($turn) {
    print "\n" x 80;
    for my $i (0 .. $SIZE - 1) {
	print "\t\t";
	for my $j (0 .. $SIZE - 1) {
	    if ($A[$i][$j] == 1) {
		print "[*] ";
	    } else {
		print "[ ] ";
	    }
	}
	print "\n";
    }
    print "\n" x 2;
    print "\tLevel: $lvl";
    print "\tTurn: $turn";
    print "\n" x 2;
}

# coordinate and ref to A
sub toggle($i, $j, $a) {
    return if ($i < 0 || $j < 0 || $i >= $SIZE || $j >= $SIZE);
    $$a[$i][$j] = ($$a[$i][$j] == 0) ? 1 : 0;
}

sub click($i, $j, $a) {
    toggle($i,$j,$a);
    toggle($i,$j+1,$a);
    toggle($i,$j-1,$a);
    toggle($i+1,$j,$a);
    toggle($i-1,$j,$a);
}

# line of input, ref to turn
sub input($line, $turn) {
    if ($line =~ m/(\d)[.,\-\ ]?+(\d)/) {
	if ($1 < 0 || $2 < 0 || $1 > $SIZE || $2 > $SIZE) {
	    say "Out of bounds, try again.";
	} else {
	    click($1-1,$2-1,\@A);
	    $$turn++;
	}
    } else {
	say "Malformed input, try again.";
    }
    return 1 if (check_win());	# game won
    return 0;
}

## ## ## ## ## ## ## ## 

while (1) {
    $lvl++;
    init_board($lvl);
    my $turn = 0;
    while (1) {
	display($turn);
	say "(Enter R to reset, N for a new game, or S for solution)";
	print "\tEnter coordinates: ";
	my $line = <STDIN>;
	chomp $line;
	if ($line =~ /R/) {
	    $turn = 0;
	    reset_board($lvl);
	} elsif ($line =~ /N/) {
	    $turn = 0;
	    init_board($lvl);
	} elsif ($line =~ /S/) {
	    display_solution($lvl);
	    last;
	} elsif (input($line, \$turn) == 1) { # game won
	    display($turn);
	    say "You won!";
	    last;
	}
    }
    print "Would you like to play again? ";
    my $line = <STDIN>;
    chomp $line;
    if ($line =~ m/^[Nn]o?/) {
	say "Thanks for playing!";
	last;
    }
}
