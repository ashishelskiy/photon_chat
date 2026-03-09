#! /usr/bin/perl -w
use IO::Socket::INET;
use IO::Select;

# auto-flush on socket
$| = 1;

my $histlimit = 100;
my $histfile  = 'tcpserver.hist';

# creating a listening socket
my $server = new IO::Socket::INET
(
  LocalHost => '0.0.0.0'
, LocalPort => '12340'
, Proto     => 'tcp'
, Listen    => 5
, Reuse     => 1
);

die "cannot create socket $!n" unless $server;

my %sockets = ();
my $data;

print "server waiting for client connection on port ".$server->sockport()."\n";

my $sel = new IO::Select( $server );
#my $cycle;
my $client_socket;
my $client_address;
my $client_port;
my $item;
my $h;
my @hist = ();
my $histcount = 0;
my $histlines = 0;
my $cmd;
my $count;

$SIG{'INT'}  = \&sig_over;

sub sig_over
{
 open( F, ">$histfile") or die "Ошибка открытия: \"$histfile\"\n";

 print "Сохранение истории в файл: \"$histfile\"\n";

 print F "!histcount: $histcount\n";
 for (@hist)
 {
  print F;
 }

 exit 0;
}

if ( open F, "<$histfile" )
{
 print "Восстановление истории из файла: \"$histfile\"\n";
 while( <F> )
 {
  if ( /^!histcount *: *(\d)$/ )
  {
   $histcount = $1;
   next;
  }

  push @hist, $_;
  ++$histlines;
 }
 close F;
}

while ( 1 )
{
 for $h ($sel->can_read)
 {
  if ( $h == $server )
  {
   $client_socket = $h->accept;

   $client_address = $client_socket->peerhost();
   $client_port    = $client_socket->peerport();
   print "connection from $client_address:$client_port\n";

   $sockets{"$client_address:$client_port"} = $client_socket;

   $sel->add( $client_socket );

   $client_socket->send( "!История на $histlimit позиций\n" );

   $count = $histcount - $histlines;
   for (@hist)
   {
    $client_socket->send( "![$count]$_" );
    ++$count;
   }

   next;
  }

  # if ( $h == 0 )
  # {
  #     sysread STDIN, my $in, 1024; # ignore
  #     $current = (grep $_ > 0 && $_ != $server, $sel->handles)
  #       [++$cycle % ($sel->count - 2 || 1)];
  #     print $current
  #       ? "switch to " . $current->peerhost . ':' .  $current->peerport. "\n"
  #         : "no clients\n"
  #         ;
  #     next;
  #  }

  if ( sysread $h,$data,1024 )
  {
   if ( $data =~ /^\\ *(\w+).*$/ )
   {
    $_ = "$1";
    next if /^$/;

    print "command check: \"$_\"\n";
    if ( $_ =~ /histclear/ )
    {
     @hist = ();
     $histlines = 0;
     $h->send( "history clear done\n" );
     next;
    }

    if ( $_ =~ /help/ )
    {
     $h->send( "help requested\nhistclear - Стирает историю для новых подключений\n" );
     next;
    }

    $h->send( "unexpected command: \"$_\"\n" );
    next;
   }

   next if $data =~ /^$/;

   push @hist, $data;
   ++$histcount;
   if ( ++$histlines > $histlimit )
   {
    shift @hist;
    --$histlines;
   }

   for (values %sockets)
   {
    if ( $_ ne $h )
    {
     $_->send( '>'.$data );
     next;
    }

    $h->send( '<'.$data );
   }

   next;
  }

  $client_address = $h->peerhost();
  $client_port    = $h->peerport();
  $sel->remove( $h );
  delete $sockets{"$client_address:$client_port"};
  print "client $client_address:$client_port exited\n";
  $h->close();
 }
}

$server->close();
