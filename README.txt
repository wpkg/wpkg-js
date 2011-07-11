Wpkg-Test Regression Suite
==========================

To make sure that all wpkg Version have no bugs,
wpkg-test can be used in the following ways:

After getting the wpkg-test from svn, e.g.
svn co https://wpkg.svn.sourceforge.net/svnroot/wpkg/wpkg/wpkg-test
start a cmd.exe under Windows. 

Now you can start the following commands:

testall		- run all tests with wpkg.js
testall M27	- run all tests with wpkg-M27.js
		  (you have to save wpkg-M27.js before, isn't included)

testset	test1_dependencies	- run one testset with wpkg.js
testset test1_dependencies M27	- run one testset with wpkg-M27.js

testone	test1_dependencies 2	- run a single test with wpkg.js
testone test1_dependencies 2 M27	- run a single test with wpkg-M27.js

All tests use a "wpkg.xml" stored in wpkg-test/, so
no interference with a "real" wpkg.xml on the test system.
Nevertheless, for certain tests, administrator rights are
needed on the test system as e.g. testsetup.exe will install and uninstall
the dummy "Wpkg Test 1.0" software within the system.

A testset can have single tests from no. 1..99.
The single tests should be documented in (testn_xxx)/Check.txt. 

After completion of test no.99 of each testset there shouldn't 
be left any package installed in wpkg-test/wpkg.xml.

Results of the tests are found in results/,
debug log files in logs/

To see if one test is ok, the wpkg-test/wpkg.xml will be compared
to compare/testn_xx/yy/wpkg.xml. After a new test is integrated,
this file will be stored automatically on first run of this test.

Further documentation will be found at
http://wpkg.org/Wpkg_tests

Please feel free to send more tests to help ensure better regression
tests for Wpkg to ftrojahn (at) smi-softmark.de for inclusion in this
suite. Hints, bug descriptions and feature suggestions are welcome, too.

F. Trojahn, May 2009
