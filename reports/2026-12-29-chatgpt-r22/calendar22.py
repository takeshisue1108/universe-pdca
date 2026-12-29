"""Verify elapsed days between mixed-style endpoints in Gazette 9198."""
from datetime import date

# Julian September 1, 1752 corresponds to Gregorian September 12.
j1_new=date(1752,9,12)
g16=date(1752,9,16)
assert [j1_new.weekday(),g16.weekday()]==[1,5]
assert (g16-j1_new).days==4
assert (g16-date(1752,9,1)).days==15
print("Gazette 9198 mixed-style endpoints:",(g16-j1_new).days,"natural days")
print("Blind same-style parse:",(g16-date(1752,9,1)).days,"nominal days")
