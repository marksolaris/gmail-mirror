gmail-mirror
============
Scripts to mirror your gmail mailbox to local disc via IMAP. This README
assumes some ability to use a unix shell and run commands. Whilst Google
loves to remove programs and accesses, these scripts worked in Aug 2026.   
  
These scripts use an app-specific password (still allowed by Google) to access
your Gmail account by IMAP.  Normally you would have to do the OAuth connection
dance instead.  
  
Install Steps  
-------------

Create your Gmail IMAP App Password and then tune what is exportable to IMAP

  https://support.google.com/mail/answer/185833  
  https://myaccount.google.com/apppasswords  
  https://mail.google.com/mail/u/0/?ui=2#settings/labels  

Use `cpan` to install the required Perl modules that these scripts use.
```
cpan install Mail::IMAPClient
cpan install IO::Socket
cpan install IO::Socket::SSL
cpan install Time::ParseDate
```

Make your local cache directory and update `top_dir` in every script. Add your Gmail username and the App Password it gave you. Remove any spaces in the App Password. Your real Google password will not work so save your time if you intend skipping that step.
```
mkdir -p /data/gmail_archive
vi fetch_gmail_accounts.pl fetch_gmail_all.pl fetch_gmail_structure.pl

my $top_dir          = '/data/gmail_archive';
my $mail_hostname    = 'imap.gmail.com';
my $mail_username    = 'first.last@gmail.org';
my $mail_password    = 'deadbeefcoffee';
```

Install these scripts somewhere in your PATH
```
sudo su - root
install -m 755 fetch_gmail_accounts.pl fetch_gmail_all.pl fetch_gmail_structure.pl /usr/local/bin
```

Running The Scripts  
-------------------
  
To use them, first prepare your `top_dir` i.e. `/data/gmail_archive` with the layout
of your Gmail directories.  
```
cd /data/gmail_archive
fetch_gmail_structure.pl
Accounts/Bank Accounts/Bank_Fees Accounts/Tax Accounts/Mafia_Loans
Accounts/Concert_Tickets Correspondence/Alice Correspondence/Bob
Correspondence/Karen/Complaints
mkdir -p <directories you want copied down to disc>
```
Don't create the `[Gmail]/Drafts` type sections, it likely will break things.
I haven't tested that.  
  
When you have your structure, run a mirror.
```
fetch_gmail_all.pl
Accounts/Bank:
Fetching 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15
Accounts/Bank_Fees:
Accounts/Tax:
Fetching 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23
Accounts/Mafia_Loans:
Fetching 1 2 3 4 5 6
Accounts/Concert_Tickets:
Fetching 1 2 3 4 5 6 7 
Correspondence/Alice:
Fetching 1 2 3
Correspondence/Bob:
Fetching 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19
Correspondence/Karen/Complaints:
Fetching 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25
26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50
51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75
76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99 100
101 102 103 104 105 106 107 108 109 110 111 112 113 114 115 116 117 118 119
120 121 122 123 124 125 126 127 128 129 130 131 132 133 134 135 136 137 138
139 140 141 142 143 144 145 146 147 148 149 150 151 152 153 154 155 156 157
158 159 160 161 162 163 164 165 166 167 168 169 170 171 172 173 174 175 176
177 178 179 180 181 182 183 184 185 186 187 188 189 190 191 192 193 194 195
196 197 198 199 200 201 202 203 204 205 206 207 208 209 210 211 212 213 214
215 216 217 218 219 220 221 222 223 224 225 226 227 228 229 230 231 232 233
234 235 236 237 238 239 240 241 242 243 244 245 246 247 248 249 250 251 252
253 254 255 256 257 258 259 260 261 262 263 264 265 266 267 268 269 270 271
272 273 274 275 276 277 278 279 280 281 282 283 284 285 286 287 288

```
If you have your account, password and directory location correct in the scripts
then it should start the copy. You will see the name of the remote section printed
and then a pause of a few seconds or even minutes as it lists and then fetches any
emails which haven't already been mirrored. So the first time it takes the longest.
Subsequent runs will be quite quick.  
  
Sometimes the IMAP connection will loudly timeout or disconnect. Re-run the `fetch_gmail_all.pl`
script and it will start fetching from where it left off.  
  
There is also an example `fetch_gmail_accounts.pl` script which shows how to quickly
just fetch one section without redoing the whole tree. I use those a lot to archive the
latest emails in a specific section which I then post-process into my internal web portals.

