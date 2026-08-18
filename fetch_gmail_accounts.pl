#!/usr/bin/perl
use strict;
use Mail::IMAPClient;
use IO::Socket;
use IO::Socket::SSL;
use Time::ParseDate;

# This script archives a particular part of your Gmail tree, it's quicker than a
# full backup in the fetch_gmail_all.pl script. Useful if you've done your monthly
# banking and want a fast copy locally. Copy and rename it and change it to any
# other section or location and have a fast copy method for those too.
#
# Config stuff
#
# Important: Set "Enable less secure apps" in https://myaccount.google.com/security
# Get an application password for Gmail IMAP (remove the spaces in what it shows)
#    Explained: https://support.google.com/mail/answer/185833
#    Manage   : https://myaccount.google.com/apppasswords
#
my $top_dir          = '/data/gmail_archive';
my $mail_hostname    = 'imap.gmail.com';
my $mail_username    = 'first.last@gmail.org';
my $mail_password    = 'deadbeefcoffee';
my $tree_top_to_scan = "${top_dir}/Accounts";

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

open(FIND, "/usr/bin/find ${tree_top_to_scan} -type d -print|");
my @account_dirs = <FIND>;
close(FIND);
chdir($top_dir);
# Check we are authenticated
if( $client->IsAuthenticated() ) {
    # Select the IMAP folder
    foreach my $account_dir (@account_dirs) {
        chomp($account_dir);
        $account_dir =~ s#^${top_dir}/##;
        #
        # Folders don't exist on gmail, already cached locally
		# Skip fetch attempt on these so error doesn't appear
        #
        next if ($account_dir eq 'Accounts/AMEX'); 
        next if ($account_dir eq 'Accounts/Tax'); 
        next if ($account_dir eq 'Accounts/Bank_Fees'); 
        next if ($account_dir eq 'Accounts/ForEx'); 
        next if ($account_dir eq 'Accounts/Mafia_Loans'); 
        next if ($account_dir eq 'Accounts/Concert_Tickets'); 
        #
        if ($client->IsConnected()) {
            if( ! $client->select($account_dir) ) {
                print STDERR "Could not select ${account_dir}: $@\n";
            } else {
                my $fetched = 0;
                if( $client->message_count($account_dir) > 0) {
                    print STDOUT "${account_dir}:\n";
                    foreach my $imap_msg ($client->search('ALL')) {
                        if ($client->IsConnected()) {
                            if ((not -e "${account_dir}/${imap_msg}") || (-z "${account_dir}/${imap_msg}")) {
                                if (not $fetched) { print STDOUT "Fetching"; $fetched++; }
                                print STDOUT " ${imap_msg}";
                                my $imap_msg_data = $client->message_string($imap_msg);
                                open(MIRROR, ">${account_dir}/${imap_msg}");
                                print MIRROR ${imap_msg_data};
                                close(MIRROR);
                            }
                        }
                    } # IsConnected
                } 
                if ($fetched) { print STDOUT "\n"; }
                $client->close($account_dir);
            }
        } # IsConnected
    }
} else {
    print STDERR "Could not authenticate against IMAP: $@\n";
    exit 1;
}
$client->done();
exit 0;
