// Which page properties decide what happens to a row that a drill-down changed, on lists and cards with
// ModifyAllowed = false or Editable = false. The steps of a test are its Ops list: O opens, DD drills down,
// the rest move or close. Mode M also calls Modify in the trigger, mode S only assigns.
// The trace holds each step, its answer, the row shown after it, errors, table OnModify (TM) and the rows at close.
codeunit 79023 "LT CR Prop Tests"
{
    Subtype = Test;

    var
        L: Codeunit "LT CR Prop Log";

    [Test] procedure LEmID_M_Close() begin LEmID('M', 'O,DD,CLOSE'); V('LEmID_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure LEmID_M_NextBack() begin LEmID('M', 'O,DD,NEXT,K1,CLOSE'); V('LEmID_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure LEmXD_M_Close() begin LEmXD('M', 'O,DD,CLOSE'); V('LEmXD_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure LEmXD_M_NextBack() begin LEmXD('M', 'O,DD,NEXT,K1,CLOSE'); V('LEmXD_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|Yes|2:new2|K1|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure LEmXD_S_Next() begin LEmXD('S', 'O,DD,NEXT,CLOSE'); V('LEmXD_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure LEmIX_M_Close() begin LEmIX('M', 'O,DD,CLOSE'); V('LEmIX_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure LEmIX_M_NextBack() begin LEmIX('M', 'O,DD,NEXT,K1,CLOSE'); V('LEmIX_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure LEmIX_S_Next() begin LEmIX('S', 'O,DD,NEXT,CLOSE'); V('LEmIX_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure LEmXX_M_Close() begin LEmXX('M', 'O,DD,CLOSE'); V('LEmXX_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure LEmXX_M_NextBack() begin LEmXX('M', 'O,DD,NEXT,K1,CLOSE'); V('LEmXX_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|Yes|2:new2|K1|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure LEmXX_S_Next() begin LEmXX('S', 'O,DD,NEXT,CLOSE'); V('LEmXX_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure NmID_M_Close() begin NmID('M', 'O,DD,CLOSE'); V('NmID_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure NmID_M_NextBack() begin NmID('M', 'O,DD,NEXT,K1,CLOSE'); V('NmID_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure NmID_S_Close() begin NmID('S', 'O,DD,CLOSE'); V('NmID_S_Close', 'O|1:new1|DD|t|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure NmID_S_NextBack() begin NmID('S', 'O,DD,NEXT,K1,CLOSE'); V('NmID_S_NextBack', 'O|1:new1|DD|t|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure NmXD_M_Close() begin NmXD('M', 'O,DD,CLOSE'); V('NmXD_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure NmXD_M_NextBack() begin NmXD('M', 'O,DD,NEXT,K1,CLOSE'); V('NmXD_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|Yes|2:new2|K1|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure NmXD_S_Close() begin NmXD('S', 'O,DD,CLOSE'); V('NmXD_S_Close', 'O|1:new1|DD|t|1:changed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure NmXD_S_NextBack() begin NmXD('S', 'O,DD,NEXT,K1,CLOSE'); V('NmXD_S_NextBack', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|K1|Yes|1:changed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure NmIX_M_Close() begin NmIX('M', 'O,DD,CLOSE'); V('NmIX_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure NmIX_M_NextBack() begin NmIX('M', 'O,DD,NEXT,K1,CLOSE'); V('NmIX_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure NmIX_S_Close() begin NmIX('S', 'O,DD,CLOSE'); V('NmIX_S_Close', 'O|1:new1|DD|t|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure NmIX_S_NextBack() begin NmIX('S', 'O,DD,NEXT,K1,CLOSE'); V('NmIX_S_NextBack', 'O|1:new1|DD|t|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure NmXX_M_Close() begin NmXX('M', 'O,DD,CLOSE'); V('NmXX_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure NmXX_M_NextBack() begin NmXX('M', 'O,DD,NEXT,K1,CLOSE'); V('NmXX_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|Yes|2:new2|K1|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure NmXX_S_Close() begin NmXX('S', 'O,DD,CLOSE'); V('NmXX_S_Close', 'O|1:new1|DD|t|1:changed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure NmXX_S_NextBack() begin NmXX('S', 'O,DD,NEXT,K1,CLOSE'); V('NmXX_S_NextBack', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|K1|Yes|1:changed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure NmXX_M_Reopen() begin NmXX('M', 'O,DD,CLOSE,O,CLOSE'); V('NmXX_M_Reopen', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|O|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure NmXX_M_ReopenNext() begin NmXX('M', 'O,DD,CLOSE,O,NEXT,CLOSE'); V('NmXX_M_ReopenNext', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|O|1:new1|NEXT|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure NmXX_M_LeftReopenKey() begin NmXX('M', 'O,DD,NEXT,CLOSE,O,K1,CLOSE'); V('NmXX_M_LeftReopenKey', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |O|1:new1|K1|Yes|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure DbNmXX_M_Close() begin DbNmXX('M', 'O,DD,CLOSE'); V('DbNmXX_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure DbNmXX_M_NextBack() begin DbNmXX('M', 'O,DD,NEXT,K1,CLOSE'); V('DbNmXX_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|Yes|2:new2|K1|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure DbNmXX_S_NextBack() begin DbNmXX('S', 'O,DD,NEXT,K1,CLOSE'); V('DbNmXX_S_NextBack', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|K1|Yes|1:changed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure DbNmXX_M_Reopen() begin DbNmXX('M', 'O,DD,CLOSE,O,CLOSE'); V('DbNmXX_M_Reopen', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|O|:|CLOSE|rows |'); end;
    [Test] procedure CNmID_M_Close() begin CNmID('M', 'O,DD,CLOSE'); V('CNmID_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure CNmID_M_NextBack() begin CNmID('M', 'O,DD,NEXT,K1,CLOSE'); V('CNmID_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure CNmID_S_Next() begin CNmID('S', 'O,DD,NEXT,CLOSE'); V('CNmID_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure CNmXX_M_Close() begin CNmXX('M', 'O,DD,CLOSE'); V('CNmXX_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CNmXX_M_NextBack() begin CNmXX('M', 'O,DD,NEXT,K1,CLOSE'); V('CNmXX_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|Yes|2:new2|K1|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CNmXX_S_Next() begin CNmXX('S', 'O,DD,NEXT,CLOSE'); V('CNmXX_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CEmID_M_Close() begin CEmID('M', 'O,DD,CLOSE'); V('CEmID_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure CEmID_M_NextBack() begin CEmID('M', 'O,DD,NEXT,K1,CLOSE'); V('CEmID_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure CEmID_S_Next() begin CEmID('S', 'O,DD,NEXT,CLOSE'); V('CEmID_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure MayListID_M_Close() begin MNMID('M', 'O,DD,CLOSE'); V('MayListID_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure MayListID_S_Next() begin MNMID('S', 'O,DD,NEXT,CLOSE'); V('MayListID_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure MayListXX_M_Close() begin MNMXX('M', 'O,DD,CLOSE'); V('MayListXX_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure MayListXX_S_Next() begin MNMXX('S', 'O,DD,NEXT,CLOSE'); V('MayListXX_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure MayCardID_M_Close() begin MCNMID('M', 'O,DD,CLOSE'); V('MayCardID_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|TM1=changed|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure MayCardID_S_Next() begin MCNMID('S', 'O,DD,NEXT,CLOSE'); V('MayCardID_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|TM1=changed|Yes|2:new2|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;

    // Cards: which InsertAllowed and DeleteAllowed matter when ModifyAllowed = false.
    [Test] procedure CNmXD_M_Close() begin CNmXD('M', 'O,DD,CLOSE'); V('CNmXD_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CNmXD_S_Close() begin CNmXD('S', 'O,DD,CLOSE'); V('CNmXD_S_Close', 'O|1:new1|DD|t|1:changed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CNmXD_S_Next() begin CNmXD('S', 'O,DD,NEXT,CLOSE'); V('CNmXD_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CNmXD_M_NextBack() begin CNmXD('M', 'O,DD,NEXT,K1,CLOSE'); V('CNmXD_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|Yes|2:new2|K1|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CNmXD_S_NextBack() begin CNmXD('S', 'O,DD,NEXT,K1,CLOSE'); V('CNmXD_S_NextBack', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|K1|Yes|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CNmIX_M_Close() begin CNmIX('M', 'O,DD,CLOSE'); V('CNmIX_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure CNmIX_S_Close() begin CNmIX('S', 'O,DD,CLOSE'); V('CNmIX_S_Close', 'O|1:new1|DD|t|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure CNmIX_S_Next() begin CNmIX('S', 'O,DD,NEXT,CLOSE'); V('CNmIX_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure CNmIX_M_NextBack() begin CNmIX('M', 'O,DD,NEXT,K1,CLOSE'); V('CNmIX_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure CNmIX_S_NextBack() begin CNmIX('S', 'O,DD,NEXT,K1,CLOSE'); V('CNmIX_S_NextBack', 'O|1:new1|DD|t|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure CEmXD_M_Close() begin CEmXD('M', 'O,DD,CLOSE'); V('CEmXD_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CEmXD_S_Close() begin CEmXD('S', 'O,DD,CLOSE'); V('CEmXD_S_Close', 'O|1:new1|DD|t|1:changed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CEmXD_S_Next() begin CEmXD('S', 'O,DD,NEXT,CLOSE'); V('CEmXD_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CEmXD_M_NextBack() begin CEmXD('M', 'O,DD,NEXT,K1,CLOSE'); V('CEmXD_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|Yes|2:new2|K1|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CEmXD_S_NextBack() begin CEmXD('S', 'O,DD,NEXT,K1,CLOSE'); V('CEmXD_S_NextBack', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|K1|Yes|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CEmIX_M_Close() begin CEmIX('M', 'O,DD,CLOSE'); V('CEmIX_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure CEmIX_S_Close() begin CEmIX('S', 'O,DD,CLOSE'); V('CEmIX_S_Close', 'O|1:new1|DD|t|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure CEmIX_S_Next() begin CEmIX('S', 'O,DD,NEXT,CLOSE'); V('CEmIX_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|CLOSE|'); end;
    [Test] procedure CEmIX_M_NextBack() begin CEmIX('M', 'O,DD,NEXT,K1,CLOSE'); V('CEmIX_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure CEmIX_S_NextBack() begin CEmIX('S', 'O,DD,NEXT,K1,CLOSE'); V('CEmIX_S_NextBack', 'O|1:new1|DD|t|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;
    [Test] procedure CEmXX_M_Close() begin CEmXX('M', 'O,DD,CLOSE'); V('CEmXX_M_Close', 'O|1:new1|DD|t|TM1=changed|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CEmXX_S_Close() begin CEmXX('S', 'O,DD,CLOSE'); V('CEmXX_S_Close', 'O|1:new1|DD|t|1:changed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CEmXX_S_Next() begin CEmXX('S', 'O,DD,NEXT,CLOSE'); V('CEmXX_S_Next', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CEmXX_M_NextBack() begin CEmXX('M', 'O,DD,NEXT,K1,CLOSE'); V('CEmXX_M_NextBack', 'O|1:new1|DD|t|TM1=changed|1:changed|NEXT|Yes|2:new2|K1|Yes|1:changed|CLOSE|rows 1=changed 2=new2 3=new3 |'); end;
    [Test] procedure CEmXX_S_NextBack() begin CEmXX('S', 'O,DD,NEXT,K1,CLOSE'); V('CEmXX_S_NextBack', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|K1|Yes|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CNmXX_S_Close() begin CNmXX('S', 'O,DD,CLOSE'); V('CNmXX_S_Close', 'O|1:new1|DD|t|1:changed|CLOSE|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|'); end;
    [Test] procedure CNmXX_S_NextBack() begin CNmXX('S', 'O,DD,NEXT,K1,CLOSE'); V('CNmXX_S_NextBack', 'O|1:new1|DD|t|1:changed|NEXT|Yes|2:new2|K1|Yes|1:new1|CLOSE|rows 1=new1 2=new2 3=new3 |'); end;
    [Test] procedure CNmID_S_Close() begin CNmID('S', 'O,DD,CLOSE'); V('CNmID_S_Close', 'O|1:new1|DD|t|1:changed|CLOSE|RAISE Page cannot be saved.|1:changed|'); end;
    [Test] procedure CNmID_S_NextBack() begin CNmID('S', 'O,DD,NEXT,K1,CLOSE'); V('CNmID_S_NextBack', 'O|1:new1|DD|t|1:changed|NEXT|No|E SaveAbort: Page cannot be saved.|1:changed|K1|Yes|1:changed|CLOSE|'); end;

    // After a refused move, from row 2: what each further move answers.
    [Test] procedure CNmID_M_MidRefused_First() begin CNmID('M', 'O,K2,DD,NEXT,FIRST,CLOSE'); V('CNmID_M_MidRefused_First', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FIRST|Yes|2:changed|CLOSE|'); end;
    [Test] procedure CNmID_M_MidRefused_Last() begin CNmID('M', 'O,K2,DD,NEXT,LAST,CLOSE'); V('CNmID_M_MidRefused_Last', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|LAST|Yes|2:changed|CLOSE|'); end;
    [Test] procedure CNmID_M_MidRefused_Prev() begin CNmID('M', 'O,K2,DD,NEXT,PREV,CLOSE'); V('CNmID_M_MidRefused_Prev', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|PREV|No|2:changed|CLOSE|'); end;
    [Test] procedure CNmID_M_MidRefused_Key() begin CNmID('M', 'O,K2,DD,NEXT,K3,CLOSE'); V('CNmID_M_MidRefused_Key', 'O|1:new1|K2|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|K3|No|2:changed|CLOSE|'); end;
    [Test] procedure LNmID_M_MidRefused_First() begin NmID('M', 'O,NEXT,DD,NEXT,FIRST,CLOSE'); V('LNmID_M_MidRefused_First', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|FIRST|No|2:changed|CLOSE|'); end;
    [Test] procedure LNmID_M_MidRefused_Last() begin NmID('M', 'O,NEXT,DD,NEXT,LAST,CLOSE'); V('LNmID_M_MidRefused_Last', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|LAST|Yes|2:changed|CLOSE|'); end;
    [Test] procedure LNmID_M_MidRefused_Prev() begin NmID('M', 'O,NEXT,DD,NEXT,PREV,CLOSE'); V('LNmID_M_MidRefused_Prev', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|PREV|No|2:changed|CLOSE|'); end;
    [Test] procedure LNmID_M_MidRefused_Next() begin NmID('M', 'O,NEXT,DD,NEXT,NEXT,CLOSE'); V('LNmID_M_MidRefused_Next', 'O|1:new1|NEXT|Yes|2:new2|DD|t|TM2=changed|2:changed|NEXT|No|E SaveAbort: Page cannot be saved.|2:changed|NEXT|No|2:changed|CLOSE|'); end;
    [Test] procedure LNmID_M_LastRow_Next() begin NmID('M', 'O,LAST,DD,NEXT,CLOSE'); V('LNmID_M_LastRow_Next', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|NEXT|No|3:changed|CLOSE|RAISE Page cannot be saved.|3:changed|'); end;
    [Test] procedure LNmID_M_LastRow_Last() begin NmID('M', 'O,LAST,DD,LAST,CLOSE'); V('LNmID_M_LastRow_Last', 'O|1:new1|LAST|Yes|3:new3|DD|t|TM3=changed|3:changed|LAST|Yes|3:changed|CLOSE|RAISE Page cannot be saved.|3:changed|'); end;

    local procedure V(Cell: Text; Expected: Text)
    begin
        if L.Trace() <> Expected then
            Error('%1: expected <%2> but the trace was <%3>', Cell, Expected, L.Trace());
    end;

    local procedure LEmID(M: Text; Ops: Text)
    var
        P: TestPage "LT CR LEmID";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure LEmXD(M: Text; Ops: Text)
    var
        P: TestPage "LT CR LEmXD";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure LEmIX(M: Text; Ops: Text)
    var
        P: TestPage "LT CR LEmIX";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure LEmXX(M: Text; Ops: Text)
    var
        P: TestPage "LT CR LEmXX";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure NmID(M: Text; Ops: Text)
    var
        P: TestPage "LT CR LNmID";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'PREV': L.Add(Format(P.Previous()));
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure NmXD(M: Text; Ops: Text)
    var
        P: TestPage "LT CR LNmXD";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure NmIX(M: Text; Ops: Text)
    var
        P: TestPage "LT CR LNmIX";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure NmXX(M: Text; Ops: Text)
    var
        P: TestPage "LT CR LNmXX";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure DbNmXX(M: Text; Ops: Text)
    var
        R: Record "LT CR Prop Row";
        P: TestPage "LT CR LNmXX Db";
        O: Text;
    begin
        L.Start(M);
        R.DeleteAll();
        L.Fill(R);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure CNmID(M: Text; Ops: Text)
    var
        P: TestPage "LT CR CNmID";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'PREV': L.Add(Format(P.Previous()));
                'FIRST': L.Add(Format(P.First()));
                'LAST': L.Add(Format(P.Last()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'K2': L.Add(Format(P.GoToKey(2)));
                'K3': L.Add(Format(P.GoToKey(3)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure CNmXD(M: Text; Ops: Text)
    var
        P: TestPage "LT CR CNmXD";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure CNmIX(M: Text; Ops: Text)
    var
        P: TestPage "LT CR CNmIX";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure CNmXX(M: Text; Ops: Text)
    var
        P: TestPage "LT CR CNmXX";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure CEmID(M: Text; Ops: Text)
    var
        P: TestPage "LT CR CEmID";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure CEmXD(M: Text; Ops: Text)
    var
        P: TestPage "LT CR CEmXD";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure CEmIX(M: Text; Ops: Text)
    var
        P: TestPage "LT CR CEmIX";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure CEmXX(M: Text; Ops: Text)
    var
        P: TestPage "LT CR CEmXX";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'K1': L.Add(Format(P.GoToKey(1)));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure MNMID(M: Text; Ops: Text)
    var
        P: TestPage "LT CR LNID May";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure MNMXX(M: Text; Ops: Text)
    var
        P: TestPage "LT CR LNXX May";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;

    local procedure MCNMID(M: Text; Ops: Text)
    var
        P: TestPage "LT CR CNID May";
        O: Text;
    begin
        L.Start(M);
        foreach O in Ops.Split(',') do begin
            L.Add(O);
            case O of
                'O': begin P.OpenView(); L.SetOpen(true); end;
                'DD': P.DD.Drilldown();
                'NEXT': L.Add(Format(P.Next()));
                'CLOSE': begin asserterror begin P.Close(); L.Err(); Error('~'); end; L.Closed(); end;
            end;
            L.Err();
            if L.IsOpen() then L.Add(P.No.Value() + ':' + P.Status.Value());
            L.Err();
        end;
    end;
}
