#!/usr/bin/perl
#
# This script prints out your Gmail sections that you have created via the
# website or app. You need to re-create those on a local directory so they
# can be used by the mail fetch script to know where to look for new emails.

# Run and choose the tree parts to archive. Don't try creating the [Gmail]/Drafts
# [Gmail]/Sent [Gmail]/Spam [Gmail]/Trash [Gmail]Trash sections, I doubt they work.
#
# Assuming you've copied the scripts to /usr/local/bin:
#
#    cd /data/gmail_archive
#    /usr/local/bin/fetch_gmail_structure.pl
#    (Large list of your whole email tree sections appear)
#    mkdir -p <tree sections>
#    /usr/local/bin/fetch_gmail_all.pl
#
use strict;
use Mail::IMAPClient;
use IO::Socket;
use IO::Socket::SSL;
use Time::ParseDate;

# Config stuff
#
# Use 'cpan install Mail::IMAPClient' for all of the 'use' module lines above, this
# program needs those to function.
#
# Important: Set "Enable less secure apps" in https://myaccount.google.com/security
# Get an application password for Gmail IMAP 
#    Explained: https://support.google.com/mail/answer/185833
#    Manage   : https://myaccount.google.com/apppasswords
#
my $top_dir       = '/data/gmail_archive';
my $mail_hostname = 'imap.gmail.com';
my $mail_username = 'first.last@gmail.org';
my $mail_password = 'deadbeefcoffee';
my $mail_ssl = 1;
my $socket = IO::Socket::SSL->new(
    PeerAddr => $mail_hostname,
    PeerPort => 993,
    Timeout => 5,
);
if( ! defined( $socket ) ) {
    print STDERR "Could not open socket to mailserver: $@\n";
    exit 1;
}
my $client = Mail::IMAPClient->new(
    Socket   => $socket,
    User     => $mail_username,
    Password => $mail_password,
    Timeout => 5,
    IgnoreSizeErrors => 1,
);
if( ! defined( $client ) ) {
    print STDERR "Could not initialize the imap client: $@\n";
    exit 1;
}

chdir($top_dir);
if( $client->IsAuthenticated() ) {
    my $folder_tree = join(" ", $client->folders);
    print STDOUT "${folder_tree}\n";
} else {
    print STDERR "Could not authenticate against IMAP: $@\n";
    exit 1;
}
$client->done();
exit 0;
