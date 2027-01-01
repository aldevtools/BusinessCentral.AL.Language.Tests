// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-filtergroup-method
// Scope: in-scope
// ModifyAll and DeleteAll while a set of filter group 1 (the global group) is given with an empty bound (FX_*) or changed
// to a filter on a FlowFilter (FT_*). The writer is a Record variable, the set belongs to a RecordRef of the log codeunit,
// and the table was written once before the statement. All four database triggers are on, except for the FT "off" cells.
// A result is: pre = the set before the statement; the log (trigger or event letter and "No.", the RecordRef's filters per
// group, n = Count(), s = the FlowField, "post" = the same value after the set changed); err; set = the set afterwards;
// rows = "No.":Note of the table without the set.
// Expected values measured as a standalone extension on BC 28.5.
// FX cells are FX_<mode>_f<field>_o<operator>_<M or D>: mode START = the set is there before the statement, REPLACE and
// GAIN = the first database event replaces Qty 2..6 by it or adds it. Field 1 = "No.", 4 = Text, 5 = Code. Operator
// 1 '>', 2 '>=', 3 '<', 4 '<=', 5 'v..', 6 '..v'. In an expected value ~ stands for the filter text of that set and
// '|R ' for 'err=E-none set=~ rows='.
codeunit 77682 "LT G1U Empty Bound Tests"
{
    Subtype = Test;

    var
        Assert: Codeunit Assert;
        C: Codeunit "LT G1U Ctx";

    local procedure Fx(Mode: Code[10]; Fld: Integer; Op: Integer; Stmt: Code[10]; Expected: Text)
    var
        Q: Record "LT G1U Req";
    begin
        Q."Table Id" := Database::"LT G1U FX";
        Q.Stmt := Stmt;
        Q.Holder := true;
        if Mode <> 'START' then
            Q.Giver := 'EV';
        Q.Mode := Mode;
        Q.Op := Op;
        Q.Fld := Fld;
        Expected := Expected.Replace('|R ', 'err=E-none set=~ rows=').Replace('~', SetText(Mode, Fld, Op));
        Run(Q, StrSubstNo('FX_%1_f%2_o%3_%4', Mode, Fld, Op, Stmt), Expected);
    end;

    local procedure SetText(Mode: Code[10]; Fld: Integer; Op: Integer): Text
    var
        Cap: Text;
        Flt: Text;
    begin
        case Fld of
            1:
                Cap := 'No.';
            4:
                Cap := 'Txt';
            5:
                Cap := 'Cd';
        end;
        case Op of
            1:
                Flt := '>''''';
            2:
                Flt := '>=''''';
            3:
                Flt := '<''''';
            4:
                Flt := '<=''''';
            5:
                Flt := '''''..';
            6:
                Flt := '..''''';
        end;
        if Mode <> 'GAIN' then
            exit('[' + Cap + ': ' + Flt + ']');
        if Fld = 1 then
            exit('[' + Cap + ': ' + Flt + ', Qty: 2..6]');
        exit('[Qty: 2..6, ' + Cap + ': ' + Flt + ']');
    end;

    // FT_<statement>_<who changes the set>_off<events off>_<a holder's Qty 2..6>_ptrue
    local procedure Ft(Stmt: Code[10]; Giver: Code[10]; EvOff: Boolean; Holder: Boolean; Expected: Text)
    var
        Q: Record "LT G1U Req";
    begin
        if EvOff then
            Q."Table Id" := Database::"LT G1U FT Off"
        else
            Q."Table Id" := Database::"LT G1U FT On";
        Q.Stmt := Stmt;
        Q.Holder := Holder;
        Q.Giver := Giver;
        Q.Mode := 'GAIN';
        Q.Op := 7;
        Q.Fld := 4;
        Run(Q, StrSubstNo('FT_%1_%2_off%3_%4_ptrue', Stmt, Giver, Format(EvOff, 0, 9), Format(Holder, 0, 9)), Expected);
    end;

    local procedure Run(var Q: Record "LT G1U Req"; Cell: Text; Expected: Text)
    var
        Actual: Text;
    begin
        if BindSubscription(C) then;
        Actual := C.RunCell(Q);
        UnbindSubscription(C);
        Assert.AreEqual(Expected, Actual, Cell);
    end;

    [Test]
    procedure FlowFilter_ModifyAll_GivenByTrigger()
    begin
        Ft('M', 'TRG', false, true, 'pre=[Qty: 2..6] OnModify 1 s20|post OnModify 1 s0|m''1'' 1[Qty: 2..6, FF: 30..50] n3 s0|OnModify 2 s30|m''2'' 1[Qty: 2..6, FF: 30..50] n3 s30|OnModify 3 s40|m''3'' 1[Qty: 2..6, FF: 30..50] n3 s40| err=E-none set=[Qty: 2..6, FF: 30..50] rows=''1'':30 ''2'':30 ''3'':30 ''9'':0');
        Ft('M', 'TRG', false, false, 'pre=[] OnModify 1 s20|post OnModify 1 s0|m''1'' 1[FF: 30..50] n4 s0|OnModify 2 s30|m''2'' 1[FF: 30..50] n4 s30|OnModify 3 s40|m''3'' 1[FF: 30..50] n4 s40|OnModify 9 s0|m''9'' 1[FF: 30..50] n4 s0| err=E-none set=[FF: 30..50] rows=''1'':30 ''2'':30 ''3'':30 ''9'':30');
        Ft('M', 'TRG', true, true, 'pre=[Qty: 2..6] OnModify 1 s20|post OnModify 1 s0|OnModify 2 s30|OnModify 3 s40| err=E-none set=[Qty: 2..6, FF: 30..50] rows=''1'':30 ''2'':30 ''3'':30 ''9'':0');
        Ft('M', 'TRG', true, false, 'pre=[] OnModify 1 s20|post OnModify 1 s0|OnModify 2 s30|OnModify 3 s40|OnModify 9 s0| err=E-none set=[FF: 30..50] rows=''1'':30 ''2'':30 ''3'':30 ''9'':30');
    end;

    [Test]
    procedure FlowFilter_DeleteAll_GivenByTrigger()
    begin
        Ft('D', 'TRG', false, true, 'pre=[Qty: 2..6] OnDelete 1 s20|post OnDelete 1 s0|d''1'' 1[Qty: 2..6, FF: 30..50] n3 s0|OnDelete 2 s30|d''2'' 1[Qty: 2..6, FF: 30..50] n2 s30|OnDelete 3 s40|d''3'' 1[Qty: 2..6, FF: 30..50] n1 s40| err=E-none set=[Qty: 2..6, FF: 30..50] rows=''9'':0');
        Ft('D', 'TRG', false, false, 'pre=[] OnDelete 1 s20|post OnDelete 1 s0|d''1'' 1[FF: 30..50] n4 s0|OnDelete 2 s30|d''2'' 1[FF: 30..50] n3 s30|OnDelete 3 s40|d''3'' 1[FF: 30..50] n2 s40|OnDelete 9 s0|d''9'' 1[FF: 30..50] n1 s0| err=E-none set=[FF: 30..50] rows=');
        Ft('D', 'TRG', true, true, 'pre=[Qty: 2..6] OnDelete 1 s20|post OnDelete 1 s0|OnDelete 2 s30|OnDelete 3 s40| err=E-none set=[Qty: 2..6, FF: 30..50] rows=''9'':0');
        Ft('D', 'TRG', true, false, 'pre=[] OnDelete 1 s20|post OnDelete 1 s0|OnDelete 2 s30|OnDelete 3 s40|OnDelete 9 s0| err=E-none set=[FF: 30..50] rows=');
    end;

    [Test]
    procedure FlowFilter_ModifyAll_GivenByEvent()
    begin
        Ft('M', 'EV', false, true, 'pre=[Qty: 2..6] OnModify 1 s20|m''1'' 1[Qty: 2..6] n3 s20|post m''1'' 1[Qty: 2..6, FF: 30..50] n3 s0|OnModify 2 s30|m''2'' 1[Qty: 2..6, FF: 30..50] n3 s30|OnModify 3 s40|m''3'' 1[Qty: 2..6, FF: 30..50] n3 s40| err=E-none set=[Qty: 2..6, FF: 30..50] rows=''1'':30 ''2'':30 ''3'':30 ''9'':0');
        Ft('M', 'EV', false, false, 'pre=[] OnModify 1 s20|m''1'' n4 s20|post m''1'' 1[FF: 30..50] n4 s0|OnModify 2 s30|m''2'' 1[FF: 30..50] n4 s30|OnModify 3 s40|m''3'' 1[FF: 30..50] n4 s40|OnModify 9 s0|m''9'' 1[FF: 30..50] n4 s0| err=E-none set=[FF: 30..50] rows=''1'':30 ''2'':30 ''3'':30 ''9'':30');
    end;

    [Test]
    procedure FlowFilter_DeleteAll_GivenByEvent()
    begin
        Ft('D', 'EV', false, true, 'pre=[Qty: 2..6] OnDelete 1 s20|d''1'' 1[Qty: 2..6] n3 s20|post d''1'' 1[Qty: 2..6, FF: 30..50] n3 s0|OnDelete 2 s30|d''2'' 1[Qty: 2..6, FF: 30..50] n2 s30|OnDelete 3 s40|d''3'' 1[Qty: 2..6, FF: 30..50] n1 s40| err=E-none set=[Qty: 2..6, FF: 30..50] rows=''9'':0');
        Ft('D', 'EV', false, false, 'pre=[] OnDelete 1 s20|d''1'' n4 s20|post d''1'' 1[FF: 30..50] n4 s0|OnDelete 2 s30|d''2'' 1[FF: 30..50] n3 s30|OnDelete 3 s40|d''3'' 1[FF: 30..50] n2 s40|OnDelete 9 s0|d''9'' 1[FF: 30..50] n1 s0| err=E-none set=[FF: 30..50] rows=');
    end;

    [Test]
    procedure Start_Key_Greater_ModifyAll()
    begin
        Fx('START', 1, 1, 'M', 'pre=~ m''A'' 1~ n4|m''B'' 1~ n4|m''C'' 1~ n4|m''D'' 1~ n4| |R '''':0 ''A'':30 ''B'':30 ''C'':30 ''D'':30');
    end;

    [Test]
    procedure Start_Key_Greater_DeleteAll()
    begin
        Fx('START', 1, 1, 'D', 'pre=~ d''A'' 1~ n4|d''B'' 1~ n3|d''C'' 1~ n2|d''D'' 1~ n1| |R '''':0');
    end;

    [Test]
    procedure Start_FromEmpty_ModifyAll()
    var
        E: Text;
    begin
        E := 'pre=~ m'''' 1~ n5|m''A'' 1~ n5|m''B'' 1~ n5|m''C'' 1~ n5|m''D'' 1~ n5| |R '''':30 ''A'':30 ''B'':30 ''C'':30 ''D'':30';
        Fx('START', 1, 2, 'M', E);
        Fx('START', 1, 5, 'M', E);
        Fx('START', 4, 2, 'M', E);
        Fx('START', 4, 5, 'M', E);
        Fx('START', 5, 2, 'M', E);
        Fx('START', 5, 5, 'M', E);
    end;

    [Test]
    procedure Start_FromEmpty_DeleteAll()
    var
        E: Text;
    begin
        E := 'pre=~ d'''' 1~ n5|d''A'' 1~ n4|d''B'' 1~ n3|d''C'' 1~ n2|d''D'' 1~ n1| |R ';
        Fx('START', 1, 2, 'D', E);
        Fx('START', 1, 5, 'D', E);
        Fx('START', 4, 2, 'D', E);
        Fx('START', 4, 5, 'D', E);
        Fx('START', 5, 2, 'D', E);
        Fx('START', 5, 5, 'D', E);
    end;

    [Test]
    procedure Start_Less_BothStatements()
    var
        E: Text;
    begin
        E := 'pre=~ |R '''':0 ''A'':0 ''B'':0 ''C'':0 ''D'':0';
        Fx('START', 1, 3, 'M', E);
        Fx('START', 1, 3, 'D', E);
        Fx('START', 4, 3, 'M', E);
        Fx('START', 4, 3, 'D', E);
        Fx('START', 5, 3, 'M', E);
        Fx('START', 5, 3, 'D', E);
    end;

    [Test]
    procedure Start_Key_UpToEmpty()
    var
        E: Text;
    begin
        E := 'pre=~ m'''' 1~ n1| |R '''':30 ''A'':0 ''B'':0 ''C'':0 ''D'':0';
        Fx('START', 1, 4, 'M', E);
        Fx('START', 1, 6, 'M', E);
        E := 'pre=~ d'''' 1~ n1| |R ''A'':0 ''B'':0 ''C'':0 ''D'':0';
        Fx('START', 1, 4, 'D', E);
        Fx('START', 1, 6, 'D', E);
    end;

    [Test]
    procedure Start_Text_Greater()
    begin
        Fx('START', 4, 1, 'M', 'pre=~ m'''' 1~ n3|m''B'' 1~ n3|m''D'' 1~ n3| |R '''':30 ''A'':0 ''B'':30 ''C'':0 ''D'':30');
        Fx('START', 4, 1, 'D', 'pre=~ d'''' 1~ n3|d''B'' 1~ n2|d''D'' 1~ n1| |R ''A'':0 ''C'':0');
    end;

    [Test]
    procedure Start_Text_UpToEmpty()
    var
        E: Text;
    begin
        E := 'pre=~ m''A'' 1~ n2|m''C'' 1~ n2| |R '''':0 ''A'':30 ''B'':0 ''C'':30 ''D'':0';
        Fx('START', 4, 4, 'M', E);
        Fx('START', 4, 6, 'M', E);
        E := 'pre=~ d''A'' 1~ n2|d''C'' 1~ n1| |R '''':0 ''B'':0 ''D'':0';
        Fx('START', 4, 4, 'D', E);
        Fx('START', 4, 6, 'D', E);
    end;

    [Test]
    procedure Start_Code_Greater()
    begin
        Fx('START', 5, 1, 'M', 'pre=~ m''A'' 1~ n3|m''B'' 1~ n3|m''D'' 1~ n3| |R '''':0 ''A'':30 ''B'':30 ''C'':0 ''D'':30');
        Fx('START', 5, 1, 'D', 'pre=~ d''A'' 1~ n3|d''B'' 1~ n2|d''D'' 1~ n1| |R '''':0 ''C'':0');
    end;

    [Test]
    procedure Start_Code_UpToEmpty()
    var
        E: Text;
    begin
        E := 'pre=~ m'''' 1~ n2|m''C'' 1~ n2| |R '''':30 ''A'':0 ''B'':0 ''C'':30 ''D'':0';
        Fx('START', 5, 4, 'M', E);
        Fx('START', 5, 6, 'M', E);
        E := 'pre=~ d'''' 1~ n2|d''C'' 1~ n1| |R ''A'':0 ''B'':0 ''D'':0';
        Fx('START', 5, 4, 'D', E);
        Fx('START', 5, 6, 'D', E);
    end;

    [Test]
    procedure Replace_Key_Greater()
    begin
        Fx('REPLACE', 1, 1, 'M', 'pre=[Qty: 2..6] m'''' 1[Qty: 2..6] n3|post m'''' 1~ n4|m''A'' 1~ n4|m''B'' 1~ n4|m''C'' 1~ n4|m''D'' 1~ n4| |R '''':30 ''A'':30 ''B'':30 ''C'':30 ''D'':30');
        Fx('REPLACE', 1, 1, 'D', 'pre=[Qty: 2..6] d'''' 1[Qty: 2..6] n3|post d'''' 1~ n4|d''A'' 1~ n4|d''B'' 1~ n3|d''C'' 1~ n2|d''D'' 1~ n1| |R ');
    end;

    [Test]
    procedure Replace_FromEmpty_ModifyAll()
    var
        E: Text;
    begin
        E := 'pre=[Qty: 2..6] m'''' 1[Qty: 2..6] n3|post m'''' 1~ n5|m''A'' 1~ n5|m''B'' 1~ n5|m''C'' 1~ n5|m''D'' 1~ n5| |R '''':30 ''A'':30 ''B'':30 ''C'':30 ''D'':30';
        Fx('REPLACE', 1, 2, 'M', E);
        Fx('REPLACE', 1, 5, 'M', E);
        Fx('REPLACE', 4, 2, 'M', E);
        Fx('REPLACE', 4, 5, 'M', E);
        Fx('REPLACE', 5, 2, 'M', E);
        Fx('REPLACE', 5, 5, 'M', E);
    end;

    [Test]
    procedure Replace_FromEmpty_DeleteAll()
    var
        E: Text;
    begin
        E := 'pre=[Qty: 2..6] d'''' 1[Qty: 2..6] n3|post d'''' 1~ n5|d''A'' 1~ n4|d''B'' 1~ n3|d''C'' 1~ n2|d''D'' 1~ n1| |R ';
        Fx('REPLACE', 1, 2, 'D', E);
        Fx('REPLACE', 1, 5, 'D', E);
        Fx('REPLACE', 4, 2, 'D', E);
        Fx('REPLACE', 4, 5, 'D', E);
        Fx('REPLACE', 5, 2, 'D', E);
        Fx('REPLACE', 5, 5, 'D', E);
    end;

    [Test]
    procedure ReplaceOrGain_Less_ModifyAll()
    var
        E: Text;
    begin
        E := 'pre=[Qty: 2..6] m'''' 1[Qty: 2..6] n3|post m'''' 1~ n0| |R '''':30 ''A'':0 ''B'':0 ''C'':0 ''D'':0';
        Fx('REPLACE', 1, 3, 'M', E);
        Fx('REPLACE', 4, 3, 'M', E);
        Fx('REPLACE', 5, 3, 'M', E);
        Fx('GAIN', 1, 3, 'M', E);
        Fx('GAIN', 4, 3, 'M', E);
        Fx('GAIN', 5, 3, 'M', E);
    end;

    [Test]
    procedure ReplaceOrGain_Less_DeleteAll()
    var
        E: Text;
    begin
        E := 'pre=[Qty: 2..6] d'''' 1[Qty: 2..6] n3|post d'''' 1~ n0| |R ''A'':0 ''B'':0 ''C'':0 ''D'':0';
        Fx('REPLACE', 1, 3, 'D', E);
        Fx('REPLACE', 4, 3, 'D', E);
        Fx('REPLACE', 5, 3, 'D', E);
        Fx('GAIN', 1, 3, 'D', E);
        Fx('GAIN', 4, 3, 'D', E);
        Fx('GAIN', 5, 3, 'D', E);
    end;

    [Test]
    procedure ReplaceOrGain_UpToEmpty_ModifyAll()
    var
        E: Text;
    begin
        E := 'pre=[Qty: 2..6] m'''' 1[Qty: 2..6] n3|post m'''' 1~ n1| |R '''':30 ''A'':0 ''B'':0 ''C'':0 ''D'':0';
        Fx('REPLACE', 1, 4, 'M', E);
        Fx('REPLACE', 1, 6, 'M', E);
        Fx('GAIN', 1, 4, 'M', E);
        Fx('GAIN', 1, 6, 'M', E);
        Fx('GAIN', 5, 4, 'M', E);
        Fx('GAIN', 5, 6, 'M', E);
    end;

    [Test]
    procedure ReplaceOrGain_UpToEmpty_DeleteAll()
    var
        E: Text;
    begin
        E := 'pre=[Qty: 2..6] d'''' 1[Qty: 2..6] n3|post d'''' 1~ n1| |R ''A'':0 ''B'':0 ''C'':0 ''D'':0';
        Fx('REPLACE', 1, 4, 'D', E);
        Fx('REPLACE', 1, 6, 'D', E);
        Fx('GAIN', 1, 4, 'D', E);
        Fx('GAIN', 1, 6, 'D', E);
        Fx('GAIN', 5, 4, 'D', E);
        Fx('GAIN', 5, 6, 'D', E);
    end;

    [Test]
    procedure Replace_Text_Greater()
    begin
        Fx('REPLACE', 4, 1, 'M', 'pre=[Qty: 2..6] m'''' 1[Qty: 2..6] n3|post m'''' 1~ n3|m''B'' 1~ n3|m''D'' 1~ n3| |R '''':30 ''A'':0 ''B'':30 ''C'':0 ''D'':30');
        Fx('REPLACE', 4, 1, 'D', 'pre=[Qty: 2..6] d'''' 1[Qty: 2..6] n3|post d'''' 1~ n3|d''B'' 1~ n2|d''D'' 1~ n1| |R ''A'':0 ''C'':0');
    end;

    [Test]
    procedure Replace_Text_UpToEmpty()
    var
        E: Text;
    begin
        E := 'pre=[Qty: 2..6] m'''' 1[Qty: 2..6] n3|post m'''' 1~ n2|m''A'' 1~ n2|m''C'' 1~ n2| |R '''':30 ''A'':30 ''B'':0 ''C'':30 ''D'':0';
        Fx('REPLACE', 4, 4, 'M', E);
        Fx('REPLACE', 4, 6, 'M', E);
        E := 'pre=[Qty: 2..6] d'''' 1[Qty: 2..6] n3|post d'''' 1~ n2|d''A'' 1~ n2|d''C'' 1~ n1| |R ''B'':0 ''D'':0';
        Fx('REPLACE', 4, 4, 'D', E);
        Fx('REPLACE', 4, 6, 'D', E);
    end;

    [Test]
    procedure Replace_Code_Greater()
    begin
        Fx('REPLACE', 5, 1, 'M', 'pre=[Qty: 2..6] m'''' 1[Qty: 2..6] n3|post m'''' 1~ n3|m''A'' 1~ n3|m''B'' 1~ n3|m''D'' 1~ n3| |R '''':30 ''A'':30 ''B'':30 ''C'':0 ''D'':30');
        Fx('REPLACE', 5, 1, 'D', 'pre=[Qty: 2..6] d'''' 1[Qty: 2..6] n3|post d'''' 1~ n3|d''A'' 1~ n3|d''B'' 1~ n2|d''D'' 1~ n1| |R ''C'':0');
    end;

    [Test]
    procedure Replace_Code_UpToEmpty()
    var
        E: Text;
    begin
        E := 'pre=[Qty: 2..6] m'''' 1[Qty: 2..6] n3|post m'''' 1~ n2|m''C'' 1~ n2| |R '''':30 ''A'':0 ''B'':0 ''C'':30 ''D'':0';
        Fx('REPLACE', 5, 4, 'M', E);
        Fx('REPLACE', 5, 6, 'M', E);
        E := 'pre=[Qty: 2..6] d'''' 1[Qty: 2..6] n3|post d'''' 1~ n2|d''C'' 1~ n1| |R ''A'':0 ''B'':0 ''D'':0';
        Fx('REPLACE', 5, 4, 'D', E);
        Fx('REPLACE', 5, 6, 'D', E);
    end;

    [Test]
    procedure Gain_KeyAndCode_Greater()
    var
        E: Text;
    begin
        E := 'pre=[Qty: 2..6] m'''' 1[Qty: 2..6] n3|post m'''' 1~ n2|m''A'' 1~ n2|m''B'' 1~ n2| |R '''':30 ''A'':30 ''B'':30 ''C'':0 ''D'':0';
        Fx('GAIN', 1, 1, 'M', E);
        Fx('GAIN', 5, 1, 'M', E);
        E := 'pre=[Qty: 2..6] d'''' 1[Qty: 2..6] n3|post d'''' 1~ n2|d''A'' 1~ n2|d''B'' 1~ n1| |R ''C'':0 ''D'':0';
        Fx('GAIN', 1, 1, 'D', E);
        Fx('GAIN', 5, 1, 'D', E);
    end;

    [Test]
    procedure Gain_FromEmpty_ModifyAll()
    var
        E: Text;
    begin
        E := 'pre=[Qty: 2..6] m'''' 1[Qty: 2..6] n3|post m'''' 1~ n3|m''A'' 1~ n3|m''B'' 1~ n3| |R '''':30 ''A'':30 ''B'':30 ''C'':0 ''D'':0';
        Fx('GAIN', 1, 2, 'M', E);
        Fx('GAIN', 1, 5, 'M', E);
        Fx('GAIN', 4, 2, 'M', E);
        Fx('GAIN', 4, 5, 'M', E);
        Fx('GAIN', 5, 2, 'M', E);
        Fx('GAIN', 5, 5, 'M', E);
    end;

    [Test]
    procedure Gain_FromEmpty_DeleteAll()
    var
        E: Text;
    begin
        E := 'pre=[Qty: 2..6] d'''' 1[Qty: 2..6] n3|post d'''' 1~ n3|d''A'' 1~ n2|d''B'' 1~ n1| |R ''C'':0 ''D'':0';
        Fx('GAIN', 1, 2, 'D', E);
        Fx('GAIN', 1, 5, 'D', E);
        Fx('GAIN', 4, 2, 'D', E);
        Fx('GAIN', 4, 5, 'D', E);
        Fx('GAIN', 5, 2, 'D', E);
        Fx('GAIN', 5, 5, 'D', E);
    end;

    [Test]
    procedure Gain_Text_Greater()
    begin
        Fx('GAIN', 4, 1, 'M', 'pre=[Qty: 2..6] m'''' 1[Qty: 2..6] n3|post m'''' 1~ n2|m''B'' 1~ n2| |R '''':30 ''A'':0 ''B'':30 ''C'':0 ''D'':0');
        Fx('GAIN', 4, 1, 'D', 'pre=[Qty: 2..6] d'''' 1[Qty: 2..6] n3|post d'''' 1~ n2|d''B'' 1~ n1| |R ''A'':0 ''C'':0 ''D'':0');
    end;

    [Test]
    procedure Gain_Text_UpToEmpty()
    var
        E: Text;
    begin
        E := 'pre=[Qty: 2..6] m'''' 1[Qty: 2..6] n3|post m'''' 1~ n1|m''A'' 1~ n1| |R '''':30 ''A'':30 ''B'':0 ''C'':0 ''D'':0';
        Fx('GAIN', 4, 4, 'M', E);
        Fx('GAIN', 4, 6, 'M', E);
        E := 'pre=[Qty: 2..6] d'''' 1[Qty: 2..6] n3|post d'''' 1~ n1|d''A'' 1~ n1| |R ''B'':0 ''C'':0 ''D'':0';
        Fx('GAIN', 4, 4, 'D', E);
        Fx('GAIN', 4, 6, 'D', E);
    end;
}
