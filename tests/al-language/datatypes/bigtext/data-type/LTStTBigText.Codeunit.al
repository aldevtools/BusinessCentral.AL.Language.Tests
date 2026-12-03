// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/bigtext/bigtext-data-type
// Scope: in-scope
// Fixtures used: table 74200, codeunit 69160 "Probe Observer"
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// BC versions: 29 (27 and 28 by CI)

codeunit 74205 "LT StT BigText"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Fresh(var Rec: Record "LT StT Rec")
    begin
        Rec.DeleteAll();
        Rec.Init();
        Rec.Id := 1;
        Rec.Insert();
    end;

    [Test]
    procedure EmptyBigText()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        T: Text;
    begin
        Observer.Observe('length', Format(Big.Length()));
        Observer.Observe('textpos', Format(Big.TextPos('a')));
        Observer.Observe('textpos-empty', Format(Big.TextPos('')));
        Big.GetSubText(T, 1, 1);
        Observer.Observe('getsubtext', 'no error');
        Observer.Expect('length', '0');
        Observer.Expect('textpos', '0');
        Observer.Expect('textpos-empty', '0');
        Observer.Expect('getsubtext', 'no error');
        Observer.Verify();
    end;

    [Test]
    procedure AddTextAtPosition()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        T: Text;
    begin
        Big.AddText('abcdef');
        Big.AddText('XY', 3);
        Big.GetSubText(T, 1);
        Observer.Observe('insert-mid', T);
        Observer.Observe('len', Format(Big.Length()));
        Big.AddText('Z', 1);
        Big.GetSubText(T, 1);
        Observer.Observe('insert-start', T);
        Big.AddText('Q', Big.Length() + 1);
        Big.GetSubText(T, 1);
        Observer.Observe('insert-end', T);
        Observer.Expect('insert-mid', 'abXYcdef');
        Observer.Expect('len', '8');
        Observer.Expect('insert-start', 'ZabXYcdef');
        Observer.Expect('insert-end', 'ZabXYcdefQ');
        Observer.Verify();
    end;

    [Test]
    procedure AddTextPositionErrors()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
    begin
        Big.AddText('abc');
        asserterror Big.AddText('x', 0);
        Observer.ObserveError('pos0');
        asserterror Big.AddText('x', -1);
        Observer.ObserveError('neg');
        Big.AddText('x', 5);
        Observer.Observe('beyond-plus-one', 'no error');
        Observer.Observe('len', Format(Big.Length()));
        Observer.Expect('pos0|text', 'The value of INSSTR parameter 3 is outside of the permitted range. The current value is: 0. The permitted range is: from 1 to 2,147,483,647.');
        Observer.Expect('pos0|code', 'OutsidePermittedRange');
        Observer.Expect('neg|text', 'The value of INSSTR parameter 3 is outside of the permitted range. The current value is: -1. The permitted range is: from 1 to 2,147,483,647.');
        Observer.Expect('neg|code', 'OutsidePermittedRange');
        Observer.Expect('beyond-plus-one', 'no error');
        Observer.Expect('len', '4');
        Observer.Verify();
    end;

    [Test]
    procedure ConvertTextAndBack()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        T: Text;
    begin
        Big.AddText('direct');
        T := Format(Big);
        Observer.Observe('format', T);
        Big.GetSubText(T, 1, 3);
        Observer.Observe('sub', T);
        Observer.Expect('format', 'direct');
        Observer.Expect('sub', 'dir');
        Observer.Verify();
    end;

    [Test]
    procedure ReadReplacesContent()
    var
        Rec: Record "LT StT Rec";
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Out.WriteText('stream');
        Rec.Modify();
        Big.AddText('previous content');
        Rec.Data.CreateInStream(Ins);
        Big.Read(Ins);
        Observer.Observe('len', Format(Big.Length()));
        Big.GetSubText(T, 1);
        Observer.Observe('text', T);
        Observer.Expect('len', '6');
        Observer.Expect('text', 'stream');
        Observer.Verify();
    end;

    [Test]
    procedure ReadFromEmptyStream()
    var
        Rec: Record "LT StT Rec";
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        Ins: InStream;
    begin
        Fresh(Rec);
        Big.AddText('previous');
        Rec.Data.CreateInStream(Ins);
        Big.Read(Ins);
        Observer.Observe('len', Format(Big.Length()));
        Observer.Expect('len', '0');
        Observer.Verify();
    end;

    [Test]
    procedure ReadBigTextThenText()
    var
        Rec: Record "LT StT Rec";
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        Out: OutStream;
        Ins: InStream;
        T: Text;
    begin
        Fresh(Rec);
        Rec.Data.CreateOutStream(Out);
        Out.WriteText('line1');
        Out.WriteText();
        Out.WriteText('line2');
        Rec.Modify();
        Rec.Data.CreateInStream(Ins);
        Big.Read(Ins);
        Observer.Observe('len', Format(Big.Length()));
        Big.GetSubText(T, 1);
        Observer.Observe('text', T);
        Observer.Observe('eos', Format(Ins.EOS()));
        Observer.Expect('len', '12');
        Observer.Expect('text', 'line1\r\nline2');
        Observer.Expect('eos', 'Yes');
        Observer.Verify();
    end;

    // Corpus issue 672 (odd AL behavior leads, part G), item 51: the BigText boundary cases that AddTextPositionErrors,
    // GetSubTextForms and TextPosForms above leave open: AddText far past the end, AddText of an empty text, and what
    // GetSubText returns for a position past the end.
    [Test]
    procedure LT_BU_BigText_MoreBoundaries()
    var
        Big: BigText;
        Observer: Codeunit "Probe Observer";
        T: Text;
        N: Integer;
    begin
        Big.AddText('abc');
        Big.AddText('x', 999);
        Big.GetSubText(T, 1);
        Observer.Observe('add at 999', T + '|' + Format(Big.Length()));
        Big.AddText('', 1);
        Big.GetSubText(T, 1);
        Observer.Observe('add empty at 1', T + '|' + Format(Big.Length()));
        T := 'old';
        N := Big.GetSubText(T, 5);
        Observer.Observe('subtext past end', '[' + T + ']|' + Format(N));
        T := 'old';
        N := Big.GetSubText(T, 4, 10);
        Observer.Observe('subtext last char long length', '[' + T + ']|' + Format(N));
        T := 'old';
        N := Big.GetSubText(T, 2, 0);
        Observer.Observe('subtext length 0', '[' + T + ']|' + Format(N));
        Clear(Big);
        T := 'old';
        N := Big.GetSubText(T, 1);
        Observer.Observe('subtext of empty', '[' + T + ']|' + Format(N));
        Observer.Observe('textpos in empty', Format(Big.TextPos('a')));
        Observer.Expect('add at 999', 'abcx|4');
        Observer.Expect('add empty at 1', 'abcx|4');
        Observer.Expect('subtext past end', '[]|0');
        Observer.Expect('subtext last char long length', '[x]|1');
        Observer.Expect('subtext length 0', '[]|0');
        Observer.Expect('subtext of empty', '[]|0');
        Observer.Expect('textpos in empty', '0');
        Observer.Verify();
    end;
}
