// A page handler types an entry too long for its field (al-runner 11383) into its page or into a part of it, and then fails with
// its own error. The log shows what the caller of RunModal or Run gets (run!), and the procedure at the top of the call stack (at=).
// Own = the entry in the page itself, Part = the entry in its part, Err = Error('own error').
//
// Rule: a handler that fails while its page or part holds the entry gives the caller of RunModal and Run the error of the page's
// close, at the line of the call, in place of the handler's own error. Without an entry the handler's error arrives. A
// ConfirmationDialog gives 'One or more errors occurred while closing the page.' and the length message for its own entry, and the
// length message alone for the entry of its part.
// Fixtures: LT OVR Cell Log, Trigger Log and Page Holder, table LT OVR Named and the pages of OVNBoundaryObjects.al; the tables and
// list parts of OVNTriggerPartObjects.al; Assert. A cell is one test: the steps, and the log BC writes for them.
// Measured on BC 28.5.
// Not measured: a handler with entries in the page and the part, other handler kinds.

codeunit 91119 "LT OVN Handler Error Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        L: Codeunit "LT OVR Cell Log";
        Steps: Text;

    local procedure Modal(PageId: Integer; HandlerSteps: Text; Expected: Text)
    begin
        L.Data(3, 2);
        Steps := HandlerSteps;
        asserterror begin
            L.Add('ret=' + Format(Page.RunModal(PageId)));
            L.Done('run');
        end;
        L.Add('at=' + L.Place());
        L.After('run');
        L.Stored('end=');
        L.Finish(Expected);
    end;

    local procedure NonModal(PageId: Integer; HandlerSteps: Text; Expected: Text)
    begin
        L.Data(3, 2);
        Steps := HandlerSteps;
        asserterror begin
            Page.Run(PageId);
            L.Done('run');
        end;
        L.Add('at=' + L.Place());
        L.After('run');
        L.Stored('end=');
        L.Finish(Expected);
    end;

    [ModalPageHandler]
    procedure CModal(var P: TestPage "LT OVR FldC")
    begin
        if Steps.Contains('Own') then
            P.Note.SetValue('abcdefghijk');
        if Steps.Contains('Part') then
            P.Lines.T.SetValue('abcdefghijk');
        if Steps.Contains('Err') then
            Error('own error');
    end;

    [ModalPageHandler]
    procedure CDModal(var P: TestPage "LT OVR FldCD")
    begin
        if Steps.Contains('Own') then
            P.Note.SetValue('abcdefghijk');
        if Steps.Contains('Part') then
            P.Lines.T.SetValue('abcdefghijk');
        if Steps.Contains('Yes') then
            P.Yes().Invoke();
        if Steps.Contains('No') then
            P.No().Invoke();
        if Steps.Contains('Err') then
            Error('own error');
    end;

    [ModalPageHandler]
    procedure LModal(var P: TestPage "LT OVR FldL")
    begin
        if Steps.Contains('Own') then
            P.Note.SetValue('abcdefghijk');
        if Steps.Contains('Part') then
            P.Lines.T.SetValue('abcdefghijk');
        if Steps.Contains('Err') then
            Error('own error');
    end;

    [ModalPageHandler]
    procedure SDModal(var P: TestPage "LT OVR FldSD")
    begin
        if Steps.Contains('Own') then
            P.Note.SetValue('abcdefghijk');
        if Steps.Contains('Part') then
            P.Lines.T.SetValue('abcdefghijk');
        if Steps.Contains('Ok') then
            P.OK().Invoke();
        if Steps.Contains('Cancel') then
            P.Cancel().Invoke();
        if Steps.Contains('Err') then
            Error('own error');
    end;

    [ModalPageHandler]
    procedure DModal(var P: TestPage "LT OVR FldD")
    begin
        if Steps.Contains('Own') then
            P.Note.SetValue('abcdefghijk');
        if Steps.Contains('Part') then
            P.Lines.T.SetValue('abcdefghijk');
        Error('own error');
    end;

    [ModalPageHandler]
    procedure WModal(var P: TestPage "LT OVR FldW")
    begin
        if Steps.Contains('Own') then
            P.Note.SetValue('abcdefghijk');
        if Steps.Contains('Part') then
            P.Lines.T.SetValue('abcdefghijk');
        Error('own error');
    end;

    [ModalPageHandler]
    procedure LPModal(var P: TestPage "LT OVR FldLP")
    begin
        if Steps.Contains('Own') then
            P.Note.SetValue('abcdefghijk');
        if Steps.Contains('Part') then
            P.Lines.T.SetValue('abcdefghijk');
        Error('own error');
    end;

    [ModalPageHandler]
    procedure NPModal(var P: TestPage "LT OVR FldNP")
    begin
        if Steps.Contains('Own') then
            P.Note.SetValue('abcdefghijk');
        if Steps.Contains('Part') then
            P.Lines.T.SetValue('abcdefghijk');
        Error('own error');
    end;

    [PageHandler]
    procedure CRun(var P: TestPage "LT OVR FldC")
    begin
        if Steps.Contains('Own') then
            P.Note.SetValue('abcdefghijk');
        if Steps.Contains('Part') then
            P.Lines.T.SetValue('abcdefghijk');
        Error('own error');
    end;

    [PageHandler]
    procedure CDRun(var P: TestPage "LT OVR FldCD")
    begin
        if Steps.Contains('Own') then
            P.Note.SetValue('abcdefghijk');
        if Steps.Contains('Part') then
            P.Lines.T.SetValue('abcdefghijk');
        Error('own error');
    end;

    [Test]
    [HandlerFunctions('CModal')]
    procedure C_None() begin Modal(Page::"LT OVR FldC", 'Err', 'at=CModal run!{Dialog|own error} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CModal')]
    procedure C_Own() begin Modal(Page::"LT OVR FldC", 'Own Err', 'at=Modal run!{StringLengthExceeded|LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CModal')]
    procedure C_Part() begin Modal(Page::"LT OVR FldC", 'Part Err', 'at=Modal run!{StringLengthExceeded|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CModal')]
    procedure C_OwnPart() begin Modal(Page::"LT OVR FldC", 'Own Part Err', 'at=CModal run!{Dialog|own error} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CModal')]
    procedure C_Part_NoError() begin Modal(Page::"LT OVR FldC", 'Part', 'at=Modal run!{TestWrapped|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CDModal')]
    procedure CD_None() begin Modal(Page::"LT OVR FldCD", 'Err', 'at=CDModal run!{Dialog|own error} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CDModal')]
    procedure CD_Own() begin Modal(Page::"LT OVR FldCD", 'Own Err', 'at=Modal run!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CDModal')]
    procedure CD_Part() begin Modal(Page::"LT OVR FldCD", 'Part Err', 'at=Modal run!{StringLengthExceeded|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CDModal')]
    procedure CD_OwnPart() begin Modal(Page::"LT OVR FldCD", 'Own Part Err', 'at=Modal run!{StringLengthExceeded|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CDModal')]
    procedure CD_Own_Yes() begin Modal(Page::"LT OVR FldCD", 'Own Yes Err', 'at=Modal run!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CDModal')]
    procedure CD_Own_No() begin Modal(Page::"LT OVR FldCD", 'Own No Err', 'at=CDModal run!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CDModal')]
    procedure CD_Part_Yes() begin Modal(Page::"LT OVR FldCD", 'Part Yes Err', 'at=CDModal run!{Dialog|own error} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CDModal')]
    procedure CD_Part_NoError() begin Modal(Page::"LT OVR FldCD", 'Part', 'at=Modal run!{TestWrapped|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('LModal')]
    procedure L_None() begin Modal(Page::"LT OVR FldL", 'Err', 'at=LModal run!{Dialog|own error} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('LModal')]
    procedure L_Own() begin Modal(Page::"LT OVR FldL", 'Own Err', 'at=Modal run!{StringLengthExceeded|LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('LModal')]
    procedure L_Part() begin Modal(Page::"LT OVR FldL", 'Part Err', 'at=Modal run!{StringLengthExceeded|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('SDModal')]
    procedure SD_None() begin Modal(Page::"LT OVR FldSD", 'Err', 'at=SDModal run!{Dialog|own error} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('SDModal')]
    procedure SD_Own() begin Modal(Page::"LT OVR FldSD", 'Own Err', 'at=Modal run!{StringLengthExceeded|LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('SDModal')]
    procedure SD_Part() begin Modal(Page::"LT OVR FldSD", 'Part Err', 'at=Modal run!{StringLengthExceeded|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('SDModal')]
    procedure SD_Own_Ok() begin Modal(Page::"LT OVR FldSD", 'Own Ok Err', 'at=SDModal run!{Dialog|own error} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('SDModal')]
    procedure SD_Own_Cancel() begin Modal(Page::"LT OVR FldSD", 'Own Cancel Err', 'at=SDModal run!{Dialog|own error} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('DModal')]
    procedure D_Own() begin Modal(Page::"LT OVR FldD", 'Own Err', 'at=Modal run!{StringLengthExceeded|LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('DModal')]
    procedure D_Part() begin Modal(Page::"LT OVR FldD", 'Part Err', 'at=Modal run!{StringLengthExceeded|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('WModal')]
    procedure W_Own() begin Modal(Page::"LT OVR FldW", 'Own Err', 'at=Modal run!{StringLengthExceeded|LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('WModal')]
    procedure W_Part() begin Modal(Page::"LT OVR FldW", 'Part Err', 'at=Modal run!{StringLengthExceeded|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('LPModal')]
    procedure LP_Own() begin Modal(Page::"LT OVR FldLP", 'Own Err', 'at=Modal run!{StringLengthExceeded|LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('LPModal')]
    procedure LP_Part() begin Modal(Page::"LT OVR FldLP", 'Part Err', 'at=Modal run!{StringLengthExceeded|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('NPModal')]
    procedure NP_Own() begin Modal(Page::"LT OVR FldNP", 'Own Err', 'at=Modal run!{StringLengthExceeded|LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('NPModal')]
    procedure NP_Part() begin Modal(Page::"LT OVR FldNP", 'Part Err', 'at=Modal run!{StringLengthExceeded|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CRun')]
    procedure Run_C_None() begin NonModal(Page::"LT OVR FldC", 'Err', 'at=CRun run!{Dialog|own error} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CRun')]
    procedure Run_C_Own() begin NonModal(Page::"LT OVR FldC", 'Own Err', 'at=NonModal run!{StringLengthExceeded|LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CRun')]
    procedure Run_C_Part() begin NonModal(Page::"LT OVR FldC", 'Part Err', 'at=NonModal run!{StringLengthExceeded|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CDRun')]
    procedure Run_CD_None() begin NonModal(Page::"LT OVR FldCD", 'Err', 'at=CDRun run!{Dialog|own error} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CDRun')]
    procedure Run_CD_Own() begin NonModal(Page::"LT OVR FldCD", 'Own Err', 'at=NonModal run!{TestWrapped|ERRS\\LEN10} end=3:H1()H2()H3()/2:1(11)2(12) '); end;

    [Test]
    [HandlerFunctions('CDRun')]
    procedure Run_CD_Part() begin NonModal(Page::"LT OVR FldCD", 'Part Err', 'at=NonModal run!{StringLengthExceeded|LEN2} end=3:H1()H2()H3()/2:1(11)2(12) '); end;
}
