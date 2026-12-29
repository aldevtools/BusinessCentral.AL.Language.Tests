// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-data-type
// Scope: in-scope
// Fixtures used: Assert (60021); own objects in R12473ErrPages.al
// local object: the triggers, subscriber and page extensions under test must be the fixture's own, and the test commits.
// Probe: al-runner issue 12427: a value typed on a TestPage, then an action, and the save before the action raises.
// Cell names: C = card, L = list, D = document; S = action on the same page, O = action on another page.
//   Site T = table OnModify, P = page OnModifyRecord, S = OnAfterModify subscriber, E = page extension OnModifyRecord.
//   Kind 01 Error, 10 duplicate Insert, 11 Get, 12 Modify, 13 Delete of a missing row, 14 FieldError, 15 divide by zero,
//   16 Evaluate, 17 text too long, 18 Error(''), 19 Error(ErrorInfo), 20 collected, 21 TestField, 22 Message, 23 Confirm.
//   Suffix N = no handler, E = the handler raises, H = the handler succeeds. G = the test ends without an error.
// Each asserted string: 1 the first Invoke, p what the page shows, 2 a second Invoke, 3 Close; hooks run in brackets,
//   then the stored value. 'F' = the site raises, 'after' = the statement after it still ran.
// Result: the error does not reach the caller. The page keeps the typed value with one validation error; an action on the
//   same page does not run, an action on another page runs. Missing and raising UI handlers behave the same, and the
//   test passes. TestField and Error('') save again at Close (Error('') also at the next action on the same page).
// Measured on BC 28.5.
// Not measured: StrMenu, modal page, request page and notification handlers; UI in a page extension or on a document
//   page; TestField on a document page; a missing handler in the action itself; a part; a hook of another app.
// BC versions: 27, 28, 29

codeunit 87943 "QK Save Error Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        D: Codeunit "QK Driver";

    local procedure Held(First: Text; V: Text; Second: Text; Third: Text): Text
    begin
        exit('1ok[' + First + ']a|pok[typed n=1 v=' + V + ']|2ok[' + Second + ']a|3ok[' + Third + ']a');
    end;

    local procedure SameP(First: Text; V: Text): Text
    begin
        exit(Held(First, V, '', ''));
    end;

    local procedure OtherP(First: Text; V: Text): Text
    begin
        exit(Held(First + ' A', V, 'A', ''));
    end;

    local procedure Check(Actual: Text; Expected: Text)
    begin
        Assert.AreEqual(Expected, Actual, 'save that raises before an action');
    end;

    [Test] procedure CS_T01() begin Check(D.Card(true, 'T', 1), SameP('R OM(a) F', 'plain')); end;
    [Test] procedure CS_T10() begin Check(D.Card(true, 'T', 10), SameP('R OM(a) F after', 'The record in table QK Row already ')); end;
    [Test] procedure CS_T11() begin Check(D.Card(true, 'T', 11), SameP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure CS_T12() begin Check(D.Card(true, 'T', 12), SameP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure CS_T13() begin Check(D.Card(true, 'T', 13), SameP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure CS_T14() begin Check(D.Card(true, 'T', 14), SameP('R OM(a) F', 'Description is wrong in QK Row Line')); end;
    [Test] procedure CS_T15() begin Check(D.Card(true, 'T', 15), SameP('R OM(a) F', 'Attempted to divide by zero.')); end;
    [Test] procedure CS_T16() begin Check(D.Card(true, 'T', 16), SameP('R OM(a) F', 'The value "abc" can''t be evaluated ')); end;
    [Test] procedure CS_T17() begin Check(D.Card(true, 'T', 17), SameP('R OM(a) F', 'The length of the string is 15, but')); end;
    [Test] procedure CS_T18() begin Check(D.Card(true, 'T', 18), '1ok[R OM(a) F]a|pok[typed n=0]|2ok[R OM(a) SA(typed) A(typed)]a|3ok[]a'); end;
    [Test] procedure CS_T19() begin Check(D.Card(true, 'T', 19), SameP('R OM(a) F', 'info raised')); end;
    [Test] procedure CS_T20() begin Check(D.Card(true, 'T', 20), SameP('R OM(a) F', 'collected raised')); end;
    [Test] procedure CS_P10() begin Check(D.Card(true, 'P', 10), SameP('R F after', 'The record in table QK Row already ')); end;
    [Test] procedure CS_P15() begin Check(D.Card(true, 'P', 15), SameP('R F', 'Attempted to divide by zero.')); end;
    [Test] procedure CS_S10() begin Check(D.Card(true, 'S', 10), SameP('R OM(a) SA(typed) F after', 'The record in table QK Row already ')); end;
    [Test] procedure CS_S15() begin Check(D.Card(true, 'S', 15), SameP('R OM(a) SA(typed) F', 'Attempted to divide by zero.')); end;

    [Test] procedure CO_T01() begin Check(D.Card(false, 'T', 1), OtherP('R OM(a) F', 'plain')); end;
    [Test] procedure CO_T10() begin Check(D.Card(false, 'T', 10), OtherP('R OM(a) F after', 'The record in table QK Row already ')); end;
    [Test] procedure CO_T11() begin Check(D.Card(false, 'T', 11), OtherP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure CO_T12() begin Check(D.Card(false, 'T', 12), OtherP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure CO_T13() begin Check(D.Card(false, 'T', 13), OtherP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure CO_T14() begin Check(D.Card(false, 'T', 14), OtherP('R OM(a) F', 'Description is wrong in QK Row Line')); end;
    [Test] procedure CO_T15() begin Check(D.Card(false, 'T', 15), OtherP('R OM(a) F', 'Attempted to divide by zero.')); end;
    [Test] procedure CO_T16() begin Check(D.Card(false, 'T', 16), OtherP('R OM(a) F', 'The value "abc" can''t be evaluated ')); end;
    [Test] procedure CO_T17() begin Check(D.Card(false, 'T', 17), OtherP('R OM(a) F', 'The length of the string is 15, but')); end;
    [Test] procedure CO_T18() begin Check(D.Card(false, 'T', 18), '1ok[R OM(a) F A]a|pok[typed n=0]|2ok[A]a|3ok[R OM(a) SA(typed)]a'); end;
    [Test] procedure CO_T19() begin Check(D.Card(false, 'T', 19), OtherP('R OM(a) F', 'info raised')); end;
    [Test] procedure CO_T20() begin Check(D.Card(false, 'T', 20), OtherP('R OM(a) F', 'collected raised')); end;
    [Test] procedure CO_P10() begin Check(D.Card(false, 'P', 10), OtherP('R F after', 'The record in table QK Row already ')); end;
    [Test] procedure CO_P15() begin Check(D.Card(false, 'P', 15), OtherP('R F', 'Attempted to divide by zero.')); end;
    [Test] procedure CO_S10() begin Check(D.Card(false, 'S', 10), OtherP('R OM(a) SA(typed) F after', 'The record in table QK Row already ')); end;
    [Test] procedure CO_S15() begin Check(D.Card(false, 'S', 15), OtherP('R OM(a) SA(typed) F', 'Attempted to divide by zero.')); end;

    [Test] procedure LS_T01() begin Check(D.List(true, 'T', 1), SameP('R OM(a) F', 'plain')); end;
    [Test] procedure LS_T10() begin Check(D.List(true, 'T', 10), SameP('R OM(a) F after', 'The record in table QK Row already ')); end;
    [Test] procedure LS_T11() begin Check(D.List(true, 'T', 11), SameP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure LS_T12() begin Check(D.List(true, 'T', 12), SameP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure LS_T13() begin Check(D.List(true, 'T', 13), SameP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure LS_T14() begin Check(D.List(true, 'T', 14), SameP('R OM(a) F', 'Description is wrong in QK Row Line')); end;
    [Test] procedure LS_T15() begin Check(D.List(true, 'T', 15), SameP('R OM(a) F', 'Attempted to divide by zero.')); end;
    [Test] procedure LS_T16() begin Check(D.List(true, 'T', 16), SameP('R OM(a) F', 'The value "abc" can''t be evaluated ')); end;
    [Test] procedure LS_T17() begin Check(D.List(true, 'T', 17), SameP('R OM(a) F', 'The length of the string is 15, but')); end;
    [Test] procedure LS_T18() begin Check(D.List(true, 'T', 18), '1ok[R OM(a) F]a|pok[typed n=0]|2ok[R OM(a) SA(typed) A(typed)]a|3ok[]a'); end;
    [Test] procedure LS_T19() begin Check(D.List(true, 'T', 19), SameP('R OM(a) F', 'info raised')); end;
    [Test] procedure LS_T20() begin Check(D.List(true, 'T', 20), SameP('R OM(a) F', 'collected raised')); end;
    [Test] procedure LS_P10() begin Check(D.List(true, 'P', 10), SameP('R F after', 'The record in table QK Row already ')); end;
    [Test] procedure LS_P15() begin Check(D.List(true, 'P', 15), SameP('R F', 'Attempted to divide by zero.')); end;
    [Test] procedure LS_S10() begin Check(D.List(true, 'S', 10), SameP('R OM(a) SA(typed) F after', 'The record in table QK Row already ')); end;
    [Test] procedure LS_S15() begin Check(D.List(true, 'S', 15), SameP('R OM(a) SA(typed) F', 'Attempted to divide by zero.')); end;

    [Test] procedure LO_T01() begin Check(D.List(false, 'T', 1), OtherP('R OM(a) F', 'plain')); end;
    [Test] procedure LO_T10() begin Check(D.List(false, 'T', 10), OtherP('R OM(a) F after', 'The record in table QK Row already ')); end;
    [Test] procedure LO_T11() begin Check(D.List(false, 'T', 11), OtherP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure LO_T12() begin Check(D.List(false, 'T', 12), OtherP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure LO_T13() begin Check(D.List(false, 'T', 13), OtherP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure LO_T14() begin Check(D.List(false, 'T', 14), OtherP('R OM(a) F', 'Description is wrong in QK Row Line')); end;
    [Test] procedure LO_T15() begin Check(D.List(false, 'T', 15), OtherP('R OM(a) F', 'Attempted to divide by zero.')); end;
    [Test] procedure LO_T16() begin Check(D.List(false, 'T', 16), OtherP('R OM(a) F', 'The value "abc" can''t be evaluated ')); end;
    [Test] procedure LO_T17() begin Check(D.List(false, 'T', 17), OtherP('R OM(a) F', 'The length of the string is 15, but')); end;
    [Test] procedure LO_T18() begin Check(D.List(false, 'T', 18), '1ok[R OM(a) F A]a|pok[typed n=0]|2ok[A]a|3ok[R OM(a) SA(typed)]a'); end;
    [Test] procedure LO_T19() begin Check(D.List(false, 'T', 19), OtherP('R OM(a) F', 'info raised')); end;
    [Test] procedure LO_T20() begin Check(D.List(false, 'T', 20), OtherP('R OM(a) F', 'collected raised')); end;
    [Test] procedure LO_P10() begin Check(D.List(false, 'P', 10), OtherP('R F after', 'The record in table QK Row already ')); end;
    [Test] procedure LO_P15() begin Check(D.List(false, 'P', 15), OtherP('R F', 'Attempted to divide by zero.')); end;
    [Test] procedure LO_S10() begin Check(D.List(false, 'S', 10), OtherP('R OM(a) SA(typed) F after', 'The record in table QK Row already ')); end;
    [Test] procedure LO_S15() begin Check(D.List(false, 'S', 15), OtherP('R OM(a) SA(typed) F', 'Attempted to divide by zero.')); end;

    [Test] procedure CS_T21() begin Check(D.Card(true, 'T', 21), Held('R OM(a) F', 'Description must be equal to ''zz'' ', '', 'R OM(a) SA(typed)')); end;
    [Test] procedure CS_P21() begin Check(D.Card(true, 'P', 21), Held('R F', 'Description must be equal to ''zz'' ', '', 'R OM(a) SA(typed)')); end;
    [Test] procedure CS_S21() begin Check(D.Card(true, 'S', 21), Held('R OM(a) SA(typed) F', 'Description must be equal to ''zz'' ', '', 'R OM(a) SA(a)')); end;
    [Test] procedure CO_T21() begin Check(D.Card(false, 'T', 21), Held('R OM(a) F A', 'Description must be equal to ''zz'' ', 'A', 'R OM(a) SA(typed)')); end;
    [Test] procedure CO_P21() begin Check(D.Card(false, 'P', 21), Held('R F A', 'Description must be equal to ''zz'' ', 'A', 'R OM(a) SA(typed)')); end;
    [Test] procedure CO_S21() begin Check(D.Card(false, 'S', 21), Held('R OM(a) SA(typed) F A', 'Description must be equal to ''zz'' ', 'A', 'R OM(a) SA(a)')); end;
    [Test] procedure LS_T21() begin Check(D.List(true, 'T', 21), Held('R OM(a) F', 'Description must be equal to ''zz'' ', '', 'R OM(a) SA(typed)')); end;

    [Test] procedure CS_T22N() begin Check(D.Card(true, 'T', 22), SameP('R OM(a) F', 'Unhandled UI: Message hello')); end;
    [Test] procedure CS_T23N() begin Check(D.Card(true, 'T', 23), SameP('R OM(a) F', 'Unhandled UI: Confirm sure?')); end;
    [Test] procedure CO_T22N() begin Check(D.Card(false, 'T', 22), OtherP('R OM(a) F', 'Unhandled UI: Message hello')); end;
    [Test] procedure CO_T23N() begin Check(D.Card(false, 'T', 23), OtherP('R OM(a) F', 'Unhandled UI: Confirm sure?')); end;
    [Test] procedure CS_P22N() begin Check(D.Card(true, 'P', 22), SameP('R F', 'Unhandled UI: Message hello')); end;
    [Test] procedure CO_P22N() begin Check(D.Card(false, 'P', 22), OtherP('R F', 'Unhandled UI: Message hello')); end;
    [Test] procedure CS_S22N() begin Check(D.Card(true, 'S', 22), SameP('R OM(a) SA(typed) F', 'Unhandled UI: Message hello')); end;
    [Test] procedure CO_S22N() begin Check(D.Card(false, 'S', 22), OtherP('R OM(a) SA(typed) F', 'Unhandled UI: Message hello')); end;
    [Test] procedure LS_T22N() begin Check(D.List(true, 'T', 22), SameP('R OM(a) F', 'Unhandled UI: Message hello')); end;

    [Test] [HandlerFunctions('MsgRaises')] procedure CS_T22E() begin Check(D.Card(true, 'T', 22), SameP('R OM(a) F', 'handler raised')); end;
    [Test] [HandlerFunctions('ConfRaises')] procedure CS_T23E() begin Check(D.Card(true, 'T', 23), SameP('R OM(a) F', 'handler raised')); end;
    [Test] [HandlerFunctions('MsgRaises')] procedure CO_T22E() begin Check(D.Card(false, 'T', 22), OtherP('R OM(a) F', 'handler raised')); end;
    [Test] [HandlerFunctions('ConfRaises')] procedure CO_T23E() begin Check(D.Card(false, 'T', 23), OtherP('R OM(a) F', 'handler raised')); end;
    [Test] [HandlerFunctions('MsgRaises')] procedure CS_P22E() begin Check(D.Card(true, 'P', 22), SameP('R F', 'handler raised')); end;
    [Test] [HandlerFunctions('MsgRaises')] procedure CO_P22E() begin Check(D.Card(false, 'P', 22), OtherP('R F', 'handler raised')); end;
    [Test] [HandlerFunctions('MsgRaises')] procedure LS_T22E() begin Check(D.List(true, 'T', 22), SameP('R OM(a) F', 'handler raised')); end;

    [Test] [HandlerFunctions('MsgOk')] procedure CS_T22H() begin Check(D.Card(true, 'T', 22), '1ok[R OM(a) F after SA(typed) A(typed)]a|pok[typed n=0]|2ok[A(a)]a|3ok[]a'); end;
    [Test] [HandlerFunctions('ConfYes')] procedure CS_T23H() begin Check(D.Card(true, 'T', 23), '1ok[R OM(a) F yes after SA(typed) A(typed)]a|pok[typed n=0]|2ok[A(a)]a|3ok[]a'); end;
    [Test] [HandlerFunctions('MsgOk')] procedure CO_T22H() begin Check(D.Card(false, 'T', 22), '1ok[R OM(a) F after SA(typed) A]a|pok[typed n=0]|2ok[A]a|3ok[]a'); end;

    [Test] procedure DS_T01() begin Check(D.Doc(true, 'T', 1), SameP('R OM(a) F', 'plain')); end;
    [Test] procedure DS_T10() begin Check(D.Doc(true, 'T', 10), SameP('R OM(a) F after', 'The record in table QK Row already ')); end;
    [Test] procedure DS_T11() begin Check(D.Doc(true, 'T', 11), SameP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure DS_T15() begin Check(D.Doc(true, 'T', 15), SameP('R OM(a) F', 'Attempted to divide by zero.')); end;
    [Test] procedure DO_T01() begin Check(D.Doc(false, 'T', 1), OtherP('R OM(a) F', 'plain')); end;
    [Test] procedure DO_T10() begin Check(D.Doc(false, 'T', 10), OtherP('R OM(a) F after', 'The record in table QK Row already ')); end;
    [Test] procedure DO_T11() begin Check(D.Doc(false, 'T', 11), OtherP('R OM(a) F', 'The QK Row does not exist. Identifi')); end;
    [Test] procedure DO_T15() begin Check(D.Doc(false, 'T', 15), OtherP('R OM(a) F', 'Attempted to divide by zero.')); end;

    [Test] procedure CS_E01() begin Check(D.Card(true, 'E', 1), SameP('R F', 'plain')); end;
    [Test] procedure CS_E10() begin Check(D.Card(true, 'E', 10), SameP('R F after', 'The record in table QK Row already ')); end;
    [Test] procedure CS_E15() begin Check(D.Card(true, 'E', 15), SameP('R F', 'Attempted to divide by zero.')); end;
    [Test] procedure CS_E21() begin Check(D.Card(true, 'E', 21), Held('R F', 'Description must be equal to ''zz'' ', '', 'R OM(a) SA(typed)')); end;
    [Test] procedure CO_E01() begin Check(D.Card(false, 'E', 1), OtherP('R F', 'plain')); end;
    [Test] procedure CO_E10() begin Check(D.Card(false, 'E', 10), OtherP('R F after', 'The record in table QK Row already ')); end;
    [Test] procedure LS_E01() begin Check(D.List(true, 'E', 1), SameP('R F', 'plain')); end;
    [Test] procedure LS_E10() begin Check(D.List(true, 'E', 10), SameP('R F after', 'The record in table QK Row already ')); end;

    [Test] procedure G_CS_Error() begin Assert.AreEqual(1, D.Green(true, 1), 'validation errors'); end;
    [Test] procedure G_CS_MsgNone() begin Assert.AreEqual(1, D.Green(true, 22), 'validation errors'); end;
    [Test] procedure G_CO_MsgNone() begin Assert.AreEqual(1, D.Green(false, 22), 'validation errors'); end;
    [Test] procedure G_CS_ConfNone() begin Assert.AreEqual(1, D.Green(true, 23), 'validation errors'); end;
    [Test] [HandlerFunctions('MsgRaises')] procedure G_CS_MsgErr() begin Assert.AreEqual(1, D.Green(true, 22), 'validation errors'); end;
    [Test] [HandlerFunctions('MsgRaises')] procedure G_CO_MsgErr() begin Assert.AreEqual(1, D.Green(false, 22), 'validation errors'); end;

    [MessageHandler]
    procedure MsgRaises(Message: Text[1024])
    begin
        Error('handler raised');
    end;

    [ConfirmHandler]
    procedure ConfRaises(Question: Text[1024]; var Reply: Boolean)
    begin
        Error('handler raised');
    end;

    [MessageHandler]
    procedure MsgOk(Message: Text[1024])
    begin
    end;

    [ConfirmHandler]
    procedure ConfYes(Question: Text[1024]; var Reply: Boolean)
    begin
        Reply := true;
    end;
}
