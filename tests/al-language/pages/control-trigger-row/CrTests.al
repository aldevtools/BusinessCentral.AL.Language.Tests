// What a page does with its row after a control trigger (drill-down, assist edit, lookup, action) changed it, or did not.
// Each test compares the whole trace: values shown, step answers, table OnModify/OnDelete (TM/TD), recorded errors (E),
// and the rows OnClosePage sees.
codeunit 79302 "LT CR Control Row Tests"
{
    Subtype = Test;

    var
        L: Codeunit "LT CR Log";
        W: Codeunit "LT CR Work";

    [Test]
    procedure Report_EmptyGetRec_InlineModify_First()
    begin
        R01('M', 'INL', 'FIRST', 1, 1);
        V('at 1:new1|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|TM1=changed|rows 1=changed |');
    end;

    [Test]
    procedure Report_Denied_Blob_InlineModify_First()
    begin
        R07('M', 'INL', 'FIRST', 1, 1, '');
        V('at 1:new1|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|rows 1=changed/0 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure Report_Denied_Blob_InlineNothing_First()
    begin
        R07('N', 'INLN', 'FIRST', 1, 1, '');
        V('at 1:new1|now 1:new1|first Yes|then 1:new1|back Yes 1:new1|rows 1=new1/0 |');
    end;

    [Test]
    procedure P01_DD_Modify_First()
    begin
        R01('M', 'DD', 'FIRST', 1, 3);
        V('at 1:new1|tDD|TM1=changed|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|TM1=changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P01_AE_Modify_First()
    begin
        R01('M', 'AE', 'FIRST', 1, 3);
        V('at 1:new1|tAE|TM1=changed|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|TM1=changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P01_LU_Modify_First()
    begin
        R01('M', 'LU', 'FIRST', 1, 3);
        V('at 1:new1|tLU|TM1=changed|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|TM1=changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P01_Action_Modify_First()
    begin
        R01('M', 'X', 'FIRST', 1, 3);
        V('at 1:new1|tX|TM1=changed|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P01_Action_Modify_Next()
    begin
        R01('M', 'X', 'NEXT', 1, 3);
        V('at 1:new1|tX|TM1=changed|now 1:changed|next Yes|then 2:new2|back Yes 1:changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P01_DD_Nothing_First()
    begin
        R01('N', 'DD', 'FIRST', 1, 3);
        V('at 1:new1|tDD|now 1:new1|first Yes|then 1:new1|back Yes 1:new1|rows 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure P01_DD_Assign_First()
    begin
        R01('S', 'DD', 'FIRST', 1, 3);
        V('at 1:new1|tDD|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|TM1=changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P01_DD_OtherVarModify_First()
    begin
        R01('O', 'DD', 'FIRST', 1, 3);
        V('at 1:new1|tDD|TM1=changed|now 1:new1|first Yes|then 1:new1|back Yes 1:new1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P01_DD_Delete_First()
    begin
        R01('D', 'DD', 'FIRST', 1, 3);
        V('at 1:new1|tDD|TD1|now 1:new1|first Yes|then 2:new2|back No 2:new2|rows 2=new2 3=new3 |');
    end;

    [Test]
    procedure P01_DD_Modify_Last()
    begin
        R01('M', 'DD', 'LAST', 1, 3);
        V('at 1:new1|tDD|TM1=changed|now 1:changed|TM1=changed|last Yes|then 3:new3|back Yes 1:changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P01_DD_Modify_Next()
    begin
        R01('M', 'DD', 'NEXT', 1, 3);
        V('at 1:new1|tDD|TM1=changed|now 1:changed|TM1=changed|next Yes|then 2:new2|back Yes 1:changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P01_DD_Modify_Previous()
    begin
        R01('M', 'DD', 'PREV', 2, 3);
        V('at 2:new2|tDD|TM2=changed|now 2:changed|TM2=changed|prev Yes|then 1:new1|back Yes 2:changed|rows 1=new1 2=changed 3=new3 |');
    end;

    [Test]
    procedure P01_DD_Modify_GoToKeySame()
    begin
        R01('M', 'DD', 'KEY', 2, 3);
        V('at 2:new2|tDD|TM2=changed|now 2:changed|TM2=changed|key Yes|then 2:changed|back Yes 2:changed|rows 1=new1 2=changed 3=new3 |');
    end;

    [Test]
    procedure P01_DD_Modify_Close()
    begin
        R01('M', 'DD', 'CLOSE', 1, 3);
        V('at 1:new1|tDD|TM1=changed|now 1:changed|TM1=changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P01_DD_Assign_Next()
    begin
        R01('S', 'DD', 'NEXT', 1, 3);
        V('at 1:new1|tDD|now 1:changed|TM1=changed|next Yes|then 2:new2|back Yes 1:changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P01_DD_Assign_Close()
    begin
        R01('S', 'DD', 'CLOSE', 1, 3);
        V('at 1:new1|tDD|now 1:changed|TM1=changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P02_NoGetRec_DD_Modify_First()
    begin
        R02('M', 'FIRST', 1);
        V('at 1:new1|tDD|TM1=changed|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|TM1=changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P02_NoGetRec_DD_Modify_Next()
    begin
        R02('M', 'NEXT', 1);
        V('at 1:new1|tDD|TM1=changed|now 1:changed|TM1=changed|next Yes|then 2:new2|back Yes 1:changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P02_NoGetRec_DD_Assign_First()
    begin
        R02('S', 'FIRST', 1);
        V('at 1:new1|tDD|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|TM1=changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P03_VarGetRec_DD_Modify_First()
    begin
        R03('M', 'FIRST', 1);
        V('G3new3|G2new2|G1new1|at 1:new1|tDD|TM1=changed|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|TM1=changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P03_VarGetRec_DD_Modify_Next()
    begin
        R03('M', 'NEXT', 1);
        V('G3new3|G2new2|G1new1|at 1:new1|tDD|TM1=changed|now 1:changed|TM1=changed|next Yes|then 2:new2|back Yes 1:changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P04_Db_DD_Modify_First()
    begin
        R04('M', 'DD', 'FIRST', 1);
        V('at 1:new1|tDD|TM1=changed|now 1:changed|db changed|first Yes|then 1:changed|back Yes 1:changed|TM1=changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P04_Db_DD_Assign_First()
    begin
        R04('S', 'DD', 'FIRST', 1);
        V('at 1:new1|tDD|now 1:changed|db new1|first Yes|then 1:changed|back Yes 1:changed|TM1=changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P04_Db_DD_OtherVarModify_First()
    begin
        R04('O', 'DD', 'FIRST', 1);
        V('at 1:new1|tDD|TM1=changed|now 1:new1|db changed|first Yes|then 1:new1|back Yes 1:new1|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P04_Db_DD_Modify_Next()
    begin
        R04('M', 'DD', 'NEXT', 1);
        V('at 1:new1|tDD|TM1=changed|now 1:changed|db changed|TM1=changed|next Yes|then 2:new2|back Yes 1:changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P04_Db_Action_Modify_First()
    begin
        R04('M', 'X', 'FIRST', 1);
        V('at 1:new1|tX|TM1=changed|now 1:changed|db changed|first Yes|then 1:changed|back Yes 1:changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P04_Db_DD_Delete_First()
    begin
        R04('D', 'DD', 'FIRST', 1);
        V('at 1:new1|tDD|TD1|now 1:new1|db none|first Yes|then 2:new2|back No 2:new2|rows 2=new2 3=new3 |');
    end;

    [Test]
    procedure P05_Db_NoGetRec_DD_Modify_First()
    begin
        R05('M', 'FIRST', 1);
        V('at 1:new1|tDD|TM1=changed|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|TM1=changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P13_Db_VarGetRec_DD_Modify_First()
    begin
        R13('M', 'FIRST', 1);
        V('G1new1|G2new2|G3new3|G1new1|at 1:new1|tDD|TM1=changed|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|TM1=changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P09_ReadOnly_DD_Nothing_First()
    begin
        R09('N', 'DD', 'FIRST');
        V('at 1:new1|tDD|now 1:new1|first Yes|then 1:new1|rows 1=new1 2=new2 3=new3 |');
    end;

    [Test]
    procedure P09_ReadOnly_DD_Modify_First()
    begin
        R09('M', 'DD', 'FIRST');
        V('at 1:new1|tDD|TM1=changed|now 1:changed|first Yes|then 1:changed|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure P09_ReadOnly_DD_Assign_First()
    begin
        R09('S', 'DD', 'FIRST');
        V('at 1:new1|tDD|now 1:changed|first Yes|then 1:changed|rows 1=new1 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure P09_ReadOnly_AE_Modify_First()
    begin
        R09('M', 'AE', 'FIRST');
        V('at 1:new1|tAE|TM1=changed|now 1:changed|first Yes|then 1:changed|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure P09_ReadOnly_LU_Modify_First()
    begin
        R09('M', 'LU', 'FIRST');
        V('at 1:new1|tLU|TM1=changed|now 1:changed|first Yes|then 1:changed|rows 1=changed 2=new2 3=new3 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure P07_Blob_DD_OtherVarModify_First()
    begin
        R07('O', 'DD', 'FIRST', 1, 3, '');
        V('at 1:new1|tDD|TM1=changed|now 1:new1|first Yes|then 1:new1|back Yes 1:new1|rows 1=changed/0 2=new2/0 3=new3/0 |');
    end;

    [Test]
    procedure P07_Blob_DD_Delete_First()
    begin
        R07('D', 'DD', 'FIRST', 1, 3, '');
        V('at 1:new1|tDD|TD1|now 1:new1|first Yes|then 2:new2|back No 2:new2|rows 2=new2/0 3=new3/0 |');
    end;

    [Test]
    procedure P07_Blob_Action_Modify_First()
    begin
        R07('M', 'X', 'FIRST', 1, 3, '');
        V('at 1:new1|tX|TM1=changed|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|rows 1=changed/0 2=new2/0 3=new3/0 |');
    end;

    [Test]
    procedure P07_Blob_DD_Modify_Next()
    begin
        R07('M', 'DD', 'NEXT', 1, 3, '');
        V('at 1:new1|tDD|TM1=changed|now 1:changed|next Yes|then 2:new2|back Yes 1:changed|rows 1=changed/0 2=new2/0 3=new3/0 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure P07_Blob_DD_Nothing_Next()
    begin
        R07('N', 'DD', 'NEXT', 1, 3, '');
        V('at 1:new1|tDD|now 1:new1|next Yes|then 2:new2|back Yes 1:new1|rows 1=new1/0 2=new2/0 3=new3/0 |');
    end;

    [Test]
    procedure P07_Content_DD_Nothing_First()
    begin
        R07('N', 'DD', 'FIRST', 1, 3, 'content');
        V('at 1:new1|tDD|now 1:new1|first Yes|then 1:new1|back Yes 1:new1|rows 1=new1/4 2=new2/4 3=new3/4 |');
    end;

    [Test]
    procedure P07_Content_DD_Modify_First()
    begin
        R07('M', 'DD', 'FIRST', 1, 3, 'content');
        V('at 1:new1|tDD|TM1=changed|now 1:changed|first Yes|then 1:changed|back Yes 1:changed|rows 1=changed/4 2=new2/4 3=new3/4 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure P07_BlobChanged_Modify_First()
    begin
        R07('B', 'DD', 'FIRST', 1, 3, '');
        V('at 1:new1|tDD|TM1=new1|now 1:new1|first Yes|then 1:new1|back Yes 1:new1|rows 1=new1/10 2=new2/0 3=new3/0 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure P07_BlobChanged_NoModify_First()
    begin
        R07('BS', 'DD', 'FIRST', 1, 3, '');
        V('at 1:new1|tDD|now 1:new1|first Yes|then 1:new1|back Yes 1:new1|rows 1=new1/0 2=new2/0 3=new3/0 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure P08_Blob_Allowed_DD_Modify_First()
    begin
        R08('M', 'FIRST', '');
        V('at 1:new1|tDD|TM1=changed|now 1:changed|first Yes|then 1:changed|TM1=changed|rows 1=changed/0 2=new2/0 3=new3/0 |');
    end;

    [Test]
    procedure P08_Blob_Allowed_DD_Assign_First()
    begin
        R08('S', 'FIRST', '');
        V('at 1:new1|tDD|now 1:changed|first Yes|then 1:changed|TM1=changed|rows 1=changed/0 2=new2/0 3=new3/0 |');
    end;

    [Test]
    procedure P08_Content_Allowed_DD_Modify_First()
    begin
        R08('M', 'FIRST', 'content');
        V('at 1:new1|tDD|TM1=changed|now 1:changed|first Yes|then 1:changed|TM1=changed|rows 1=changed/4 2=new2/4 3=new3/4 |');
    end;

    [Test]
    procedure P08_BlobChanged_Allowed_Modify_First()
    begin
        R08('B', 'FIRST', '');
        V('at 1:new1|tDD|TM1=new1|now 1:new1|first Yes|then 1:new1|TM1=new1|rows 1=new1/10 2=new2/0 3=new3/0 |');
    end;

    [Test]
    procedure P10_DbBlob_DD_Modify_First()
    begin
        R10('M', 'FIRST', '');
        V('at 1:new1|tDD|TM1=changed|now 1:changed|db changed|first Yes|then 1:changed|rows 1=changed/0 2=new2/0 3=new3/0 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure P11_BlobGetRec_DD_Modify_Next()
    begin
        R11('M', 'NEXT');
        V('at 1:new1|tDD|TM1=changed|now 1:changed|next Yes|then 2:new2|back Yes 1:changed|rows 1=changed/0 2=new2/0 3=new3/0 |E SaveAbort: Page cannot be saved.|');
    end;

    [Test]
    procedure P12_Card_DD_Modify_First()
    begin
        R12('M', 'FIRST');
        V('at 1:new1|tDD|TM1=changed|now 1:changed|TM1=changed|first Yes|then 1:changed|back Yes 1:changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P12_Card_DD_Modify_Next()
    begin
        R12('M', 'NEXT');
        V('at 1:new1|tDD|TM1=changed|now 1:changed|TM1=changed|next Yes|then 2:new2|back Yes 1:changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure P12_Card_DD_Assign_First()
    begin
        R12('S', 'FIRST');
        V('at 1:new1|tDD|now 1:changed|TM1=changed|first Yes|then 1:changed|back Yes 1:changed|rows 1=changed 2=new2 3=new3 |');
    end;

    [Test]
    procedure Q09_Modify_Next_Close()
    begin
        S09('M', 'NEXT', 1);
        V('tDD|TM1=changed|NEXT Yes|read 2:new2|rows 1=changed 2=new2 3=new3 |CLOSE |after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q09_Modify_Close()
    begin
        S09('M', '', 1);
        V('tDD|TM1=changed|rows 1=changed 2=new2 3=new3 |CLOSE |E SaveAbort: Page cannot be saved.|after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q09_Modify_Last_Close()
    begin
        S09('M', 'LAST', 1);
        V('tDD|TM1=changed|LAST Yes|read 3:new3|rows 1=changed 2=new2 3=new3 |CLOSE |after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q09_Modify_Previous_Close()
    begin
        S09('M', 'PREV', 2);
        V('tDD|TM2=changed|PREV Yes|read 1:new1|rows 1=new1 2=changed 3=new3 |CLOSE |after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q09_Modify_GoToKey_Close()
    begin
        S09('M', 'KEY', 1);
        V('tDD|TM1=changed|KEY Yes|read 1:changed|rows 1=changed 2=new2 3=new3 |CLOSE |E SaveAbort: Page cannot be saved.|after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q09_Modify_FirstFromRow2_Close()
    begin
        S09('M', 'FIRST', 2);
        V('tDD|TM2=changed|FIRST Yes|read 1:new1|rows 1=new1 2=changed 3=new3 |CLOSE |after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q09_Assign_Next_Close()
    begin
        S09('S', 'NEXT', 1);
        V('tDD|NEXT Yes|read 2:new2|rows 1=new1 2=new2 3=new3 |CLOSE |after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q06_Modify_Close()
    begin
        S06('M', '', 1);
        V('tDD|TM1=changed|CLOSE raised|E TestWrapped: Page cannot be saved.|after 1:changed|');
    end;

    [Test]
    procedure Q06_Modify_Next_Close()
    begin
        S06('M', 'NEXT', 1);
        V('tDD|TM1=changed|NEXT No|E SaveAbort: Page cannot be saved.|read 1:changed|CLOSE |after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q06_Modify_Last_Close()
    begin
        S06('M', 'LAST', 1);
        V('tDD|TM1=changed|LAST Yes|E SaveAbort: Page cannot be saved.|read 1:changed|CLOSE |after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q06_Modify_Previous_Close()
    begin
        S06('M', 'PREV', 2);
        V('tDD|TM2=changed|PREV No|E SaveAbort: Page cannot be saved.|read 2:changed|CLOSE |after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q06_Modify_GoToKey_Close()
    begin
        S06('M', 'KEY', 1);
        V('tDD|TM1=changed|KEY Yes|read 1:changed|CLOSE raised|E TestWrapped: Page cannot be saved.|after 1:changed|');
    end;

    [Test]
    procedure Q06_Modify_FirstFromRow2_Close()
    begin
        S06('M', 'FIRST', 2);
        V('tDD|TM2=changed|FIRST No|E SaveAbort: Page cannot be saved.|read 2:changed|CLOSE |after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q06_Assign_Close()
    begin
        S06('S', '', 1);
        V('tDD|CLOSE raised|E TestWrapped: Page cannot be saved.|after 1:changed|');
    end;

    [Test]
    procedure Q06_Assign_Next_Close()
    begin
        S06('S', 'NEXT', 1);
        V('tDD|NEXT No|E SaveAbort: Page cannot be saved.|read 1:changed|CLOSE |after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q14_Modify_Close()
    begin
        S14('M');
        V('tDD|TM1=changed|CLOSE raised|E TestWrapped: Page cannot be saved.|after 1:changed|');
    end;

    [Test]
    procedure Q15_OnModifyRecord_Modify_Close()
    begin
        S15('M', '');
        V('tDD|TM1=changed|rows 1=changed 2=new2 3=new3 |CLOSE |E SaveAbort: Page cannot be saved.|after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q15_OnModifyRecord_Modify_Next_Close()
    begin
        S15('M', 'NEXT');
        V('tDD|TM1=changed|NEXT Yes|read 2:new2|rows 1=changed 2=new2 3=new3 |CLOSE |after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q15_OnModifyRecord_Modify_First_Close()
    begin
        S15('M', 'FIRST');
        V('tDD|TM1=changed|FIRST Yes|read 1:changed|rows 1=changed 2=new2 3=new3 |CLOSE |E SaveAbort: Page cannot be saved.|after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q16_VarGetRec_ReadOnly_Modify_Close()
    begin
        S16('M', '');
        V('tDD|TM1=changed|rows 1=changed 2=new2 3=new3 |CLOSE |E SaveAbort: Page cannot be saved.|after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    [Test]
    procedure Q16_VarGetRec_ReadOnly_Modify_Next_Close()
    begin
        S16('M', 'NEXT');
        V('tDD|TM1=changed|NEXT Yes|read 2:new2|rows 1=changed 2=new2 3=new3 |CLOSE |after raised|E TestPageNotOpened: The TestPage is not open.|');
    end;

    local procedure V(Expected: Text)
    begin
        if L.Trace() <> Expected then
            Error('Expected <%1> but the trace was <%2>', Expected, L.Trace());
    end;

    local procedure Seed(Mode: Text; BlobState: Text)
    var
        R: Record "LT CR Row";
        B: Record "LT CR Blob Row";
    begin
        R.DeleteAll();
        B.DeleteAll();
        L.Start(Mode, BlobState, 3);
        W.Fill(R);
        W.FillBlob(B);
        L.Start(Mode, BlobState, 3);
    end;

    local procedure Result(Name: Text; Ok: Boolean; Txt: Text)
    begin
        if Ok then
            L.Add(Name + ' ' + Txt)
        else
            L.Add(Name + ' raised');
        L.Err();
    end;

    local procedure R01(Mode: Text; Kind: Text; Stp: Text; Row: Integer; Rows: Integer)
    var
        P: TestPage "LT CR P01";
    begin
        L.Start(Mode, '', Rows);
        P.OpenView();
        if Row = 1 then
            P.First()
        else
            P.GoToKey(Row);
        L.Add('at ' + P.No.Value() + ':' + P.Status.Value());
        case Kind of
            'DD':
                P.DD.Drilldown();
            'AE':
                P.AE.AssistEdit();
            'LU':
                P.LU.Lookup();
            'X':
                P.X.Invoke();
            'INL':
                P.InlineM.Drilldown();
        end;
        L.Err();
        L.Add('now ' + P.No.Value() + ':' + P.Status.Value());
        case Stp of
            'FIRST':
                L.Add('first ' + Format(P.First()));
            'LAST':
                L.Add('last ' + Format(P.Last()));
            'NEXT':
                L.Add('next ' + Format(P.Next()));
            'PREV':
                L.Add('prev ' + Format(P.Previous()));
            'KEY':
                L.Add('key ' + Format(P.GoToKey(Row)));
            'CLOSE':
                P.Close();
        end;
        L.Err();
        if Stp = 'CLOSE' then
            exit;
        L.Add('then ' + P.No.Value() + ':' + P.Status.Value());
        L.Add('back ' + Format(P.GoToKey(Row)) + ' ' + P.No.Value() + ':' + P.Status.Value());
        L.Err();
        P.Close();
        L.Err();
    end;

    local procedure R02(Mode: Text; Stp: Text; Row: Integer)
    var
        P: TestPage "LT CR P02";
    begin
        L.Start(Mode, '', 3);
        P.OpenView();
        P.First();
        L.Add('at ' + P.No.Value() + ':' + P.Status.Value());
        P.DD.Drilldown();
        L.Err();
        L.Add('now ' + P.No.Value() + ':' + P.Status.Value());
        if Stp = 'FIRST' then
            L.Add('first ' + Format(P.First()))
        else
            L.Add('next ' + Format(P.Next()));
        L.Err();
        L.Add('then ' + P.No.Value() + ':' + P.Status.Value());
        L.Add('back ' + Format(P.GoToKey(Row)) + ' ' + P.No.Value() + ':' + P.Status.Value());
        L.Err();
        P.Close();
        L.Err();
    end;

    local procedure R03(Mode: Text; Stp: Text; Row: Integer)
    var
        P: TestPage "LT CR P03";
    begin
        L.Start(Mode, '', 3);
        P.OpenView();
        P.First();
        L.Add('at ' + P.No.Value() + ':' + P.Status.Value());
        P.DD.Drilldown();
        L.Err();
        L.Add('now ' + P.No.Value() + ':' + P.Status.Value());
        if Stp = 'FIRST' then
            L.Add('first ' + Format(P.First()))
        else
            L.Add('next ' + Format(P.Next()));
        L.Err();
        L.Add('then ' + P.No.Value() + ':' + P.Status.Value());
        L.Add('back ' + Format(P.GoToKey(Row)) + ' ' + P.No.Value() + ':' + P.Status.Value());
        L.Err();
        P.Close();
        L.Err();
    end;

    local procedure R04(Mode: Text; Kind: Text; Stp: Text; Row: Integer)
    var
        P: TestPage "LT CR P04";
        R: Record "LT CR Row";
    begin
        Seed(Mode, '');
        P.OpenView();
        P.First();
        L.Add('at ' + P.No.Value() + ':' + P.Status.Value());
        if Kind = 'X' then
            P.X.Invoke()
        else
            P.DD.Drilldown();
        L.Err();
        L.Add('now ' + P.No.Value() + ':' + P.Status.Value());
        if R.Get(1) then
            L.Add('db ' + R.Status)
        else
            L.Add('db none');
        if Stp = 'FIRST' then
            L.Add('first ' + Format(P.First()))
        else
            L.Add('next ' + Format(P.Next()));
        L.Err();
        L.Add('then ' + P.No.Value() + ':' + P.Status.Value());
        L.Add('back ' + Format(P.GoToKey(Row)) + ' ' + P.No.Value() + ':' + P.Status.Value());
        L.Err();
        P.Close();
        L.Err();
    end;

    local procedure R05(Mode: Text; Stp: Text; Row: Integer)
    var
        P: TestPage "LT CR P05";
    begin
        Seed(Mode, '');
        P.OpenView();
        P.First();
        L.Add('at ' + P.No.Value() + ':' + P.Status.Value());
        P.DD.Drilldown();
        L.Err();
        L.Add('now ' + P.No.Value() + ':' + P.Status.Value());
        if Stp = 'FIRST' then
            L.Add('first ' + Format(P.First()))
        else
            L.Add('next ' + Format(P.Next()));
        L.Err();
        L.Add('then ' + P.No.Value() + ':' + P.Status.Value());
        L.Add('back ' + Format(P.GoToKey(Row)) + ' ' + P.No.Value() + ':' + P.Status.Value());
        L.Err();
        P.Close();
        L.Err();
    end;

    local procedure R07(Mode: Text; Kind: Text; Stp: Text; Row: Integer; Rows: Integer; BlobState: Text)
    var
        P: TestPage "LT CR P07";
    begin
        L.Start(Mode, BlobState, Rows);
        P.OpenView();
        P.First();
        L.Add('at ' + P.No.Value() + ':' + P.Status.Value());
        case Kind of
            'DD':
                P.DD.Drilldown();
            'X':
                P.X.Invoke();
            'INL':
                P.InlineM.Drilldown();
            'INLN':
                P.InlineN.Drilldown();
        end;
        L.Err();
        L.Add('now ' + P.No.Value() + ':' + P.Status.Value());
        if Stp = 'FIRST' then
            L.Add('first ' + Format(P.First()))
        else
            L.Add('next ' + Format(P.Next()));
        L.Err();
        L.Add('then ' + P.No.Value() + ':' + P.Status.Value());
        L.Add('back ' + Format(P.GoToKey(Row)) + ' ' + P.No.Value() + ':' + P.Status.Value());
        L.Err();
        P.Close();
        L.Err();
    end;

    local procedure R08(Mode: Text; Stp: Text; BlobState: Text)
    var
        P: TestPage "LT CR P08";
    begin
        L.Start(Mode, BlobState, 3);
        P.OpenView();
        P.First();
        L.Add('at ' + P.No.Value() + ':' + P.Status.Value());
        P.DD.Drilldown();
        L.Err();
        L.Add('now ' + P.No.Value() + ':' + P.Status.Value());
        L.Add('first ' + Format(P.First()));
        L.Err();
        L.Add('then ' + P.No.Value() + ':' + P.Status.Value());
        P.Close();
        L.Err();
    end;

    local procedure R09(Mode: Text; Kind: Text; Stp: Text)
    var
        P: TestPage "LT CR P09";
    begin
        L.Start(Mode, '', 3);
        P.OpenView();
        P.First();
        L.Add('at ' + P.No.Value() + ':' + P.Status.Value());
        case Kind of
            'DD':
                P.DD.Drilldown();
            'AE':
                P.AE.AssistEdit();
            'LU':
                P.LU.Lookup();
        end;
        L.Err();
        L.Add('now ' + P.No.Value() + ':' + P.Status.Value());
        L.Add('first ' + Format(P.First()));
        L.Err();
        L.Add('then ' + P.No.Value() + ':' + P.Status.Value());
        P.Close();
        L.Err();
    end;

    local procedure R10(Mode: Text; Stp: Text; BlobState: Text)
    var
        P: TestPage "LT CR P10";
        B: Record "LT CR Blob Row";
    begin
        Seed(Mode, BlobState);
        P.OpenView();
        P.First();
        L.Add('at ' + P.No.Value() + ':' + P.Status.Value());
        P.DD.Drilldown();
        L.Err();
        L.Add('now ' + P.No.Value() + ':' + P.Status.Value());
        B.Get(1);
        L.Add('db ' + B.Status);
        L.Add('first ' + Format(P.First()));
        L.Err();
        L.Add('then ' + P.No.Value() + ':' + P.Status.Value());
        P.Close();
        L.Err();
    end;

    local procedure R11(Mode: Text; Stp: Text)
    var
        P: TestPage "LT CR P11";
    begin
        L.Start(Mode, '', 3);
        P.OpenView();
        P.First();
        L.Add('at ' + P.No.Value() + ':' + P.Status.Value());
        P.DD.Drilldown();
        L.Err();
        L.Add('now ' + P.No.Value() + ':' + P.Status.Value());
        if Stp = 'FIRST' then
            L.Add('first ' + Format(P.First()))
        else
            L.Add('next ' + Format(P.Next()));
        L.Err();
        L.Add('then ' + P.No.Value() + ':' + P.Status.Value());
        L.Add('back ' + Format(P.GoToKey(1)) + ' ' + P.No.Value() + ':' + P.Status.Value());
        L.Err();
        P.Close();
        L.Err();
    end;

    local procedure R12(Mode: Text; Stp: Text)
    var
        P: TestPage "LT CR P12";
    begin
        L.Start(Mode, '', 3);
        P.OpenView();
        P.GoToKey(1);
        L.Add('at ' + P.No.Value() + ':' + P.Status.Value());
        P.DD.Drilldown();
        L.Err();
        L.Add('now ' + P.No.Value() + ':' + P.Status.Value());
        if Stp = 'FIRST' then
            L.Add('first ' + Format(P.First()))
        else
            L.Add('next ' + Format(P.Next()));
        L.Err();
        L.Add('then ' + P.No.Value() + ':' + P.Status.Value());
        L.Add('back ' + Format(P.GoToKey(1)) + ' ' + P.No.Value() + ':' + P.Status.Value());
        L.Err();
        P.Close();
        L.Err();
    end;

    local procedure R13(Mode: Text; Stp: Text; Row: Integer)
    var
        P: TestPage "LT CR P13";
    begin
        Seed(Mode, '');
        P.OpenView();
        P.First();
        L.Add('at ' + P.No.Value() + ':' + P.Status.Value());
        P.DD.Drilldown();
        L.Err();
        L.Add('now ' + P.No.Value() + ':' + P.Status.Value());
        L.Add('first ' + Format(P.First()));
        L.Err();
        L.Add('then ' + P.No.Value() + ':' + P.Status.Value());
        L.Add('back ' + Format(P.GoToKey(Row)) + ' ' + P.No.Value() + ':' + P.Status.Value());
        L.Err();
        P.Close();
        L.Err();
    end;

    [TryFunction]
    local procedure T09(var P: TestPage "LT CR P09"; What: Text; Row: Integer; var Txt: Text)
    begin
        case What of
            'FIRST':
                Txt := Format(P.First());
            'LAST':
                Txt := Format(P.Last());
            'NEXT':
                Txt := Format(P.Next());
            'PREV':
                Txt := Format(P.Previous());
            'KEY':
                Txt := Format(P.GoToKey(Row));
            'CLOSE':
                P.Close();
            'READ':
                Txt := P.No.Value() + ':' + P.Status.Value();
        end;
    end;

    [TryFunction]
    local procedure T06(var P: TestPage "LT CR P06"; What: Text; Row: Integer; var Txt: Text)
    begin
        case What of
            'FIRST':
                Txt := Format(P.First());
            'LAST':
                Txt := Format(P.Last());
            'NEXT':
                Txt := Format(P.Next());
            'PREV':
                Txt := Format(P.Previous());
            'KEY':
                Txt := Format(P.GoToKey(Row));
            'CLOSE':
                P.Close();
            'READ':
                Txt := P.No.Value() + ':' + P.Status.Value();
        end;
    end;

    [TryFunction]
    local procedure T14(var P: TestPage "LT CR P14"; What: Text; var Txt: Text)
    begin
        case What of
            'CLOSE':
                P.Close();
            'READ':
                Txt := P.No.Value() + ':' + P.Status.Value();
        end;
    end;

    [TryFunction]
    local procedure T15(var P: TestPage "LT CR P15"; What: Text; var Txt: Text)
    begin
        case What of
            'FIRST':
                Txt := Format(P.First());
            'NEXT':
                Txt := Format(P.Next());
            'CLOSE':
                P.Close();
            'READ':
                Txt := P.No.Value() + ':' + P.Status.Value();
        end;
    end;

    [TryFunction]
    local procedure T16(var P: TestPage "LT CR P16"; What: Text; var Txt: Text)
    begin
        case What of
            'NEXT':
                Txt := Format(P.Next());
            'CLOSE':
                P.Close();
            'READ':
                Txt := P.No.Value() + ':' + P.Status.Value();
        end;
    end;

    local procedure S09(Mode: Text; Stp: Text; Row: Integer)
    var
        P: TestPage "LT CR P09";
        Txt: Text;
    begin
        L.Start(Mode, '', 3);
        P.OpenView();
        if Row = 1 then
            P.First()
        else
            P.GoToKey(Row);
        P.DD.Drilldown();
        L.Err();
        if Stp <> '' then begin
            Result(Stp, T09(P, Stp, Row, Txt), Txt);
            Result('read', T09(P, 'READ', Row, Txt), Txt);
        end;
        Txt := '';
        Result('CLOSE', T09(P, 'CLOSE', Row, Txt), '');
        Result('after', T09(P, 'READ', Row, Txt), Txt);
    end;

    local procedure S06(Mode: Text; Stp: Text; Row: Integer)
    var
        P: TestPage "LT CR P06";
        Txt: Text;
    begin
        L.Start(Mode, '', 3);
        P.OpenView();
        if Row = 1 then
            P.First()
        else
            P.GoToKey(Row);
        P.DD.Drilldown();
        L.Err();
        if Stp <> '' then begin
            Result(Stp, T06(P, Stp, Row, Txt), Txt);
            Result('read', T06(P, 'READ', Row, Txt), Txt);
        end;
        Txt := '';
        Result('CLOSE', T06(P, 'CLOSE', Row, Txt), '');
        Result('after', T06(P, 'READ', Row, Txt), Txt);
    end;

    local procedure S14(Mode: Text)
    var
        P: TestPage "LT CR P14";
        Txt: Text;
    begin
        L.Start(Mode, '', 3);
        P.OpenView();
        P.First();
        P.DD.Drilldown();
        L.Err();
        Result('CLOSE', T14(P, 'CLOSE', Txt), '');
        Result('after', T14(P, 'READ', Txt), Txt);
    end;

    local procedure S15(Mode: Text; Stp: Text)
    var
        P: TestPage "LT CR P15";
        Txt: Text;
    begin
        L.Start(Mode, '', 3);
        P.OpenView();
        P.First();
        P.DD.Drilldown();
        L.Err();
        if Stp <> '' then begin
            Result(Stp, T15(P, Stp, Txt), Txt);
            Result('read', T15(P, 'READ', Txt), Txt);
        end;
        Txt := '';
        Result('CLOSE', T15(P, 'CLOSE', Txt), '');
        Result('after', T15(P, 'READ', Txt), Txt);
    end;

    local procedure S16(Mode: Text; Stp: Text)
    var
        P: TestPage "LT CR P16";
        Txt: Text;
    begin
        L.Start(Mode, '', 3);
        P.OpenView();
        P.First();
        P.DD.Drilldown();
        L.Err();
        if Stp <> '' then begin
            Result(Stp, T16(P, Stp, Txt), Txt);
            Result('read', T16(P, 'READ', Txt), Txt);
        end;
        Txt := '';
        Result('CLOSE', T16(P, 'CLOSE', Txt), '');
        Result('after', T16(P, 'READ', Txt), Txt);
    end;
}
