codeunit 95301 "LT MRM Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "LT MRM Log";
        Assert: Codeunit Assert;

    local procedure Stream(var InS: InStream; var Temp: Record "LT MRM Blob" temporary; Value: Text)
    var
        OutS: OutStream;
    begin
        Temp.Data.CreateOutStream(OutS);
        OutS.WriteText(Value);
        Temp.Data.CreateInStream(InS);
    end;

    [Test]
    procedure A00_Base()
    var
        Row: Record "LT MRM D 01";
        New: Record "LT MRM D 01";
        Again: Record "LT MRM D 01";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[11 1 1|1,1] ae2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'A00_Base');
    end;

    [Test]
    procedure A_Body_read()
    var
        Row: Record "LT MRM D 02";
        New: Record "LT MRM D 02";
        Again: Record "LT MRM D 02";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('od1[11 1 1|1,1] ae1[11 1 1|1,1] od2[11 1 1|1,1] ae2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'A_Body_read');
    end;

    [Test]
    procedure A_Body_write()
    var
        Row: Record "LT MRM D 03";
        New: Record "LT MRM D 03";
        Again: Record "LT MRM D 03";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[11 1 1|1,1] ae2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'A_Body_write');
    end;

    [Test]
    procedure A_Body_mod()
    var
        Row: Record "LT MRM D 04";
        New: Record "LT MRM D 04";
        Again: Record "LT MRM D 04";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[11 1 2|1,1] ae2[11 1 2|1,2] end[00 0 2] var[0,0]', Log.Get(), 'A_Body_mod');
    end;

    [Test]
    procedure A_Ext_obd()
    var
        Row: Record "LT MRM D 05";
        New: Record "LT MRM D 05";
        Again: Record "LT MRM D 05";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('xb1[11 1 1|1,1] ae1[11 1 1|1,1] xb2[11 1 1|1,1] ae2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'A_Ext_obd');
    end;

    [Test]
    procedure A_Ext_od()
    var
        Row: Record "LT MRM D 06";
        New: Record "LT MRM D 06";
        Again: Record "LT MRM D 06";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('xo1[11 1 1|1,1] ae1[11 1 1|1,1] xo2[11 1 1|1,1] ae2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'A_Ext_od');
    end;

    [Test]
    procedure A_Ext_oad()
    var
        Row: Record "LT MRM D 07";
        New: Record "LT MRM D 07";
        Again: Record "LT MRM D 07";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('xa1[11 1 1|1,1] ae1[11 1 1|1,1] xa2[11 1 1|1,1] ae2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'A_Ext_oad');
    end;

    [Test]
    procedure A_Event_none()
    var
        Row: Record "LT MRM D 08";
        New: Record "LT MRM D 08";
        Again: Record "LT MRM D 08";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('end[00 0 1] var[0,0]', Log.Get(), 'A_Event_none');
    end;

    [Test]
    procedure A_Event_before()
    var
        Row: Record "LT MRM D 09";
        New: Record "LT MRM D 09";
        Again: Record "LT MRM D 09";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('be1[11 1 1|1,1] be2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'A_Event_before');
    end;

    [Test]
    procedure A_Rows_1()
    var
        Row: Record "LT MRM D 01";
        New: Record "LT MRM D 01";
        Again: Record "LT MRM D 01";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 1);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[1 1|1,1] end[0 0] var[0,0]', Log.Get(), 'A_Rows_1');
    end;

    [Test]
    procedure A_Rows_10()
    var
        Row: Record "LT MRM D 01";
        New: Record "LT MRM D 01";
        Again: Record "LT MRM D 01";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 10 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 10);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae2[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae3[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae4[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae5[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae6[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae7[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae8[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae9[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae10[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] end[0000000000 0 1 1 1 1 1 1 1 1 1] var[0,0]', Log.Get(), 'A_Rows_10');
    end;

    [Test]
    procedure A_Size_3()
    var
        Row: Record "LT MRM D 01";
        New: Record "LT MRM D 01";
        Again: Record "LT MRM D 01";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 3 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[11 3 3|1,3] ae2[11 3 3|1,3] end[00 0 3] var[0,0]', Log.Get(), 'A_Size_3');
    end;

    [Test]
    procedure A_Holder()
    var
        Row: Record "LT MRM D 01";
        New: Record "LT MRM D 01";
        Again: Record "LT MRM D 01";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(New);
        New."No." := 99;
        New.Pics := Row.Pics;
        New.Insert();
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(99) then
                    Log.Add('row99[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[11 1 1|1,1] ae2[11 1 1|1,1] end[00 1 0] var[0,1] row99[0,1]', Log.Get(), 'A_Holder');
    end;

    [Test]
    procedure B00_Base()
    var
        Row: Record "LT MRM D 10";
        New: Record "LT MRM D 10";
        Again: Record "LT MRM D 10";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('od1[11 1 1|1,1] xa1[11 1 1|1,1] od2[11 1 1|1,1] xa2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'B00_Base');
    end;

    [Test]
    procedure B_Body_none()
    var
        Row: Record "LT MRM D 11";
        New: Record "LT MRM D 11";
        Again: Record "LT MRM D 11";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('xa1[11 1 1|1,1] xa2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'B_Body_none');
    end;

    [Test]
    procedure B_Body_write()
    var
        Row: Record "LT MRM D 12";
        New: Record "LT MRM D 12";
        Again: Record "LT MRM D 12";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('xa1[11 1 1|1,1] xa2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'B_Body_write');
    end;

    [Test]
    procedure B_Body_mod()
    var
        Row: Record "LT MRM D 13";
        New: Record "LT MRM D 13";
        Again: Record "LT MRM D 13";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('xa1[11 1 2|1,1] xa2[11 1 2|1,2] end[00 0 2] var[0,0]', Log.Get(), 'B_Body_mod');
    end;

    [Test]
    procedure B_Ext_none()
    var
        Row: Record "LT MRM D 14";
        New: Record "LT MRM D 14";
        Again: Record "LT MRM D 14";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('od1[11 1 1|1,1] od2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'B_Ext_none');
    end;

    [Test]
    procedure B_Ext_obd()
    var
        Row: Record "LT MRM D 15";
        New: Record "LT MRM D 15";
        Again: Record "LT MRM D 15";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('xb1[11 1 1|1,1] od1[11 1 1|1,1] xb2[11 1 1|1,1] od2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'B_Ext_obd');
    end;

    [Test]
    procedure B_Ext_od()
    var
        Row: Record "LT MRM D 16";
        New: Record "LT MRM D 16";
        Again: Record "LT MRM D 16";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('od1[11 1 1|1,1] xo1[11 1 1|1,1] od2[11 1 1|1,1] xo2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'B_Ext_od');
    end;

    [Test]
    procedure B_Event_before()
    var
        Row: Record "LT MRM D 17";
        New: Record "LT MRM D 17";
        Again: Record "LT MRM D 17";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('be1[11 1 1|1,1] od1[11 1 1|1,1] xa1[11 1 1|1,1] be2[11 1 1|1,1] od2[11 1 1|1,1] xa2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'B_Event_before');
    end;

    [Test]
    procedure B_Event_after()
    var
        Row: Record "LT MRM D 18";
        New: Record "LT MRM D 18";
        Again: Record "LT MRM D 18";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('od1[11 1 1|1,1] xa1[11 1 1|1,1] ae1[11 1 1|1,1] od2[11 1 1|1,1] xa2[11 1 1|1,1] ae2[11 1 1|1,1] end[00 0 1] var[0,0]', Log.Get(), 'B_Event_after');
    end;

    [Test]
    procedure B_Rows_1()
    var
        Row: Record "LT MRM D 10";
        New: Record "LT MRM D 10";
        Again: Record "LT MRM D 10";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 1);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('od1[1 1|1,1] xa1[1 1|1,1] end[0 0] var[0,0]', Log.Get(), 'B_Rows_1');
    end;

    [Test]
    procedure B_Rows_10()
    var
        Row: Record "LT MRM D 10";
        New: Record "LT MRM D 10";
        Again: Record "LT MRM D 10";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 10 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 10);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('od1[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] xa1[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] od2[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] xa2[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] od3[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] xa3[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] od4[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] xa4[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] od5[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] xa5[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] od6[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] xa6[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] od7[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] xa7[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] od8[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] xa8[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] od9[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] xa9[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] od10[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] xa10[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] end[0000000000 0 1 1 1 1 1 1 1 1 1] var[0,0]', Log.Get(), 'B_Rows_10');
    end;

    [Test]
    procedure B_Size_3()
    var
        Row: Record "LT MRM D 10";
        New: Record "LT MRM D 10";
        Again: Record "LT MRM D 10";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 3 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('od1[11 3 3|1,3] xa1[11 3 3|1,3] od2[11 3 3|1,3] xa2[11 3 3|1,3] end[00 0 3] var[0,0]', Log.Get(), 'B_Size_3');
    end;

    [Test]
    procedure B_Holder()
    var
        Row: Record "LT MRM D 10";
        New: Record "LT MRM D 10";
        Again: Record "LT MRM D 10";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(New);
        New."No." := 99;
        New.Pics := Row.Pics;
        New.Insert();
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(99) then
                    Log.Add('row99[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('od1[11 1 1|1,1] xa1[11 1 1|1,1] od2[11 1 1|1,1] xa2[11 1 1|1,1] end[00 1 0] var[0,1] row99[0,1]', Log.Get(), 'B_Holder');
    end;

    [Test]
    procedure P_Event_none_Rows_1()
    var
        Row: Record "LT MRM D 08";
        New: Record "LT MRM D 08";
        Again: Record "LT MRM D 08";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 1);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('end[0 0] var[0,0]', Log.Get(), 'P_Event_none_Rows_1');
    end;

    [Test]
    procedure P_Event_none_Rows_10()
    var
        Row: Record "LT MRM D 08";
        New: Record "LT MRM D 08";
        Again: Record "LT MRM D 08";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 10 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 10);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('end[0000000000 0 1 1 1 1 1 1 1 1 1] var[0,0]', Log.Get(), 'P_Event_none_Rows_10');
    end;

    [Test]
    procedure P_Event_none_Holder()
    var
        Row: Record "LT MRM D 08";
        New: Record "LT MRM D 08";
        Again: Record "LT MRM D 08";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(New);
        New."No." := 99;
        New.Pics := Row.Pics;
        New.Insert();
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(99) then
                    Log.Add('row99[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('end[00 1 0] var[0,1] row99[0,1]', Log.Get(), 'P_Event_none_Holder');
    end;

    [Test]
    procedure P_Event_before_Rows_1()
    var
        Row: Record "LT MRM D 09";
        New: Record "LT MRM D 09";
        Again: Record "LT MRM D 09";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 1);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('be1[1 1|1,1] end[0 0] var[0,0]', Log.Get(), 'P_Event_before_Rows_1');
    end;

    [Test]
    procedure P_Event_before_Rows_10()
    var
        Row: Record "LT MRM D 09";
        New: Record "LT MRM D 09";
        Again: Record "LT MRM D 09";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 10 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.SetRange("No.", 1, 10);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('be1[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] be2[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] be3[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] be4[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] be5[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] be6[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] be7[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] be8[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] be9[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] be10[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] end[0000000000 0 1 1 1 1 1 1 1 1 1] var[0,0]', Log.Get(), 'P_Event_before_Rows_10');
    end;

    [Test]
    procedure P_Event_before_Holder()
    var
        Row: Record "LT MRM D 09";
        New: Record "LT MRM D 09";
        Again: Record "LT MRM D 09";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(New);
        New."No." := 99;
        New.Pics := Row.Pics;
        New.Insert();
        Row.Get(1);
        Row.SetRange("No.", 1, 2);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(99) then
                    Log.Add('row99[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('be1[11 1 1|1,1] be2[11 1 1|1,1] end[00 1 0] var[0,1] row99[0,1]', Log.Get(), 'P_Event_before_Holder');
    end;

    [Test]
    procedure A_Holder_Rows_10()
    var
        Row: Record "LT MRM D 01";
        New: Record "LT MRM D 01";
        Again: Record "LT MRM D 01";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 10 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(New);
        New."No." := 99;
        New.Pics := Row.Pics;
        New.Insert();
        Row.Get(1);
        Row.SetRange("No.", 1, 10);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(99) then
                    Log.Add('row99[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae2[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae3[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae4[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae5[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae6[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae7[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae8[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae9[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] ae10[1111111111 1 1 1 1 1 1 1 1 1 1|1,1] end[0000000000 1 0 1 1 1 1 1 1 1 1] var[0,1] row99[0,1]', Log.Get(), 'A_Holder_Rows_10');
    end;

    [Test]
    procedure A_Holder_Rows_3()
    var
        Row: Record "LT MRM D 01";
        New: Record "LT MRM D 01";
        Again: Record "LT MRM D 01";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 3 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(New);
        New."No." := 99;
        New.Pics := Row.Pics;
        New.Insert();
        Row.Get(1);
        Row.SetRange("No.", 1, 3);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(99) then
                    Log.Add('row99[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[111 1 1 1|1,1] ae2[111 1 1 1|1,1] ae3[111 1 1 1|1,1] end[000 1 0 1] var[0,1] row99[0,1]', Log.Get(), 'A_Holder_Rows_3');
    end;

    [Test]
    procedure A_HolderSecond_Rows_3()
    var
        Row: Record "LT MRM D 01";
        New: Record "LT MRM D 01";
        Again: Record "LT MRM D 01";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 3 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(2);
        Clear(New);
        New."No." := 99;
        New.Pics := Row.Pics;
        New.Insert();
        Row.Get(1);
        Row.SetRange("No.", 1, 3);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(99) then
                    Log.Add('row99[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[111 1 1 1|1,1] ae2[111 1 1 1|1,1] ae3[111 1 1 1|1,1] end[000 0 1 1] var[0,0] row99[0,1]', Log.Get(), 'A_HolderSecond_Rows_3');
    end;

    [Test]
    procedure A_FirstBlank_Rows_3()
    var
        Row: Record "LT MRM D 01";
        New: Record "LT MRM D 01";
        Again: Record "LT MRM D 01";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 3 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(Row.Pics);
        Row.Modify();
        Row.Get(1);
        Row.SetRange("No.", 1, 3);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[111 0 1 1|1,0] ae2[111 0 1 1|1,1] ae3[111 0 1 1|1,1] end[000 0 0 1] var[0,0]', Log.Get(), 'A_FirstBlank_Rows_3');
    end;

    [Test]
    procedure D_TwoSets_FirstBlank()
    var
        Row: Record "LT MRM Two Sets";
        New: Record "LT MRM Two Sets";
        Again: Record "LT MRM Two Sets";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            New.Insert();
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'More' + Format(I) + '-' + Format(J));
                New.More.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.More.Count() do
                Log.NoteSetItem(I, 1, New.More.MediaId(), New.More.Item(J));
        end;
        Row.Get(1);
        Clear(Row.Pics);
        Row.Modify();
        Row.Get(1);
        Row.Delete(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Pics.Count()) + ',' + Format(Row.More.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Pics.Count()) + ',' + Format(Again.More.Count()) + '] ');
        Assert.AreEqual('ae1[ 0 1|0,1] end[ 0 0] var[0,0]', Log.Get(), 'D_TwoSets_FirstBlank');
    end;

    [Test]
    procedure D_TwoSets_FirstHeld()
    var
        Row: Record "LT MRM Two Sets";
        New: Record "LT MRM Two Sets";
        Again: Record "LT MRM Two Sets";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            New.Insert();
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'More' + Format(I) + '-' + Format(J));
                New.More.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.More.Count() do
                Log.NoteSetItem(I, 1, New.More.MediaId(), New.More.Item(J));
        end;
        Row.Get(1);
        Clear(New);
        New."No." := 99;
        New.Pics := Row.Pics;
        New.Insert();
        Row.Get(1);
        Row.Delete(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Pics.Count()) + ',' + Format(Row.More.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Pics.Count()) + ',' + Format(Again.More.Count()) + '] ');
        Assert.AreEqual('ae1[ 1 1|1,1] end[ 1 0] var[1,0]', Log.Get(), 'D_TwoSets_FirstHeld');
    end;

    [Test]
    procedure D_TwoSets_DeleteAll()
    var
        Row: Record "LT MRM Two Sets";
        New: Record "LT MRM Two Sets";
        Again: Record "LT MRM Two Sets";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            New.Insert();
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'More' + Format(I) + '-' + Format(J));
                New.More.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.More.Count() do
                Log.NoteSetItem(I, 1, New.More.MediaId(), New.More.Item(J));
        end;
        Row.Get(1);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Pics.Count()) + ',' + Format(Row.More.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Pics.Count()) + ',' + Format(Again.More.Count()) + '] ');
        Assert.AreEqual('ae1[ 1 1 1 1|1,1] ae2[ 1 1 1 1|1,1] end[ 0 1 1 1] var[0,1]', Log.Get(), 'D_TwoSets_DeleteAll');
    end;

    [Test]
    procedure D_TwoMedia_DeleteAll()
    var
        Row: Record "LT MRM Two Media";
        New: Record "LT MRM Two Media";
        Again: Record "LT MRM Two Media";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            Stream(InS, Temp, 'Other' + Format(I));
            New.Other.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            Log.NoteMedia(New.Other.MediaId());
        end;
        Row.Get(1);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Other.HasValue(), 0, 2) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Other.HasValue(), 0, 2) + '] ');
        Assert.AreEqual('ae1[1111|1,1] ae2[1111|1,1] end[0000] var[0,0]', Log.Get(), 'D_TwoMedia_DeleteAll');
    end;

    [Test]
    procedure K_ClearMedia()
    var
        Row: Record "LT MRM Drop";
        New: Record "LT MRM Drop";
        Again: Record "LT MRM Drop";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(Row.Content);
        Row.Modify(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        if Again.Get(2) then
                    Log.Add('row2[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('end[0 1] var[0,1] row1[0,1]', Log.Get(), 'K_ClearMedia');
    end;

    [Test]
    procedure K_ClearMedia_Shared()
    var
        Row: Record "LT MRM Drop";
        New: Record "LT MRM Drop";
        Again: Record "LT MRM Drop";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(New);
        New."No." := 2;
        New.Content := Row.Content;
        New.Insert();
        Row.Get(1);
        Clear(Row.Content);
        Row.Modify(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        if Again.Get(2) then
                    Log.Add('row2[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('end[1 1] var[0,1] row1[0,1] row2[1,0]', Log.Get(), 'K_ClearMedia_Shared');
    end;

    [Test]
    procedure K_ClearSet()
    var
        Row: Record "LT MRM Drop";
        New: Record "LT MRM Drop";
        Again: Record "LT MRM Drop";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(Row.Pics);
        Row.Modify(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        if Again.Get(2) then
                    Log.Add('row2[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('end[1 0] var[1,0] row1[1,0]', Log.Get(), 'K_ClearSet');
    end;

    [Test]
    procedure K_ClearSet_Shared()
    var
        Row: Record "LT MRM Drop";
        New: Record "LT MRM Drop";
        Again: Record "LT MRM Drop";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(New);
        New."No." := 2;
        New.Pics := Row.Pics;
        New.Insert();
        Row.Get(1);
        Clear(Row.Pics);
        Row.Modify(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        if Again.Get(2) then
                    Log.Add('row2[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('end[1 1] var[1,0] row1[1,0] row2[0,1]', Log.Get(), 'K_ClearSet_Shared');
    end;

    [Test]
    procedure D_TwoMedia()
    var
        Row: Record "LT MRM Two Media";
        New: Record "LT MRM Two Media";
        Again: Record "LT MRM Two Media";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            Stream(InS, Temp, 'Other' + Format(I));
            New.Other.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            Log.NoteMedia(New.Other.MediaId());
        end;
        Row.Get(1);
        Row.Delete(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Other.HasValue(), 0, 2) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Other.HasValue(), 0, 2) + '] ');
        Assert.AreEqual('ae1[11|1,1] end[00] var[0,0]', Log.Get(), 'D_TwoMedia');
    end;

    [Test]
    procedure D_TwoSets()
    var
        Row: Record "LT MRM Two Sets";
        New: Record "LT MRM Two Sets";
        Again: Record "LT MRM Two Sets";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            New.Insert();
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'More' + Format(I) + '-' + Format(J));
                New.More.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.More.Count() do
                Log.NoteSetItem(I, 1, New.More.MediaId(), New.More.Item(J));
        end;
        Row.Get(1);
        Row.Delete(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Pics.Count()) + ',' + Format(Row.More.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Pics.Count()) + ',' + Format(Again.More.Count()) + '] ');
        Assert.AreEqual('ae1[ 1 1|1,1] end[ 0 1] var[0,1]', Log.Get(), 'D_TwoSets');
    end;

    [Test]
    procedure D_SetOnly()
    var
        Row: Record "LT MRM Set Only";
        New: Record "LT MRM Set Only";
        Again: Record "LT MRM Set Only";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            New.Insert();
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Row.Delete(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[ 1|1] end[ 0] var[0]', Log.Get(), 'D_SetOnly');
    end;

    [Test]
    procedure M_Record_none()
    var
        Row: Record "LT MRM Modify";
        New: Record "LT MRM Modify";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
        end;
        Commit();
        Log.Reset2('');
        ClearLastError();
        Row.Get(1);
        Stream(InS, Temp, 'second');
        Row.Content.ImportStream(InS, 'b.txt');
        Log.NoteMedia(Row.Content.MediaId());
        Row.Modify(true);
        Log.Quiet();
        Row.Get(1);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + '] ');
        Log.Add(' row=' + Log.Which(Row.Content.MediaId()) + ' ');
        Log.Add('stored[' + Format(Row.Content.HasValue(), 0, 2) + ']');
        Assert.AreEqual('am1[11|1] end[01] var[1]  row=2 stored[1]', Log.Get(), 'M_Record_none');
    end;

    [Test]
    procedure M_Record_err()
    var
        Row: Record "LT MRM Modify";
        New: Record "LT MRM Modify";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
        end;
        Commit();
        Log.Reset2('ERR');
        ClearLastError();
        Row.Get(1);
        Stream(InS, Temp, 'second');
        Row.Content.ImportStream(InS, 'b.txt');
        Log.NoteMedia(Row.Content.MediaId());
        asserterror begin
            Row.Modify(true);
        end;
        Log.Add('E=' + GetLastErrorText() + ' ');
        Log.Quiet();
        Row.Get(1);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + '] ');
        Log.Add(' err=' + GetLastErrorText() + ' row=' + Log.Which(Row.Content.MediaId()) + ' ');
        Log.Add('stored[' + Format(Row.Content.HasValue(), 0, 2) + ']');
        Assert.AreEqual('am1[11|1] E=stop end[10] var[1]  err=stop row=1 stored[1]', Log.Get(), 'M_Record_err');
    end;

    [Test]
    procedure M_Record_commit()
    var
        Row: Record "LT MRM Modify";
        New: Record "LT MRM Modify";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
        end;
        Commit();
        Log.Reset2('COMMIT');
        ClearLastError();
        Row.Get(1);
        Stream(InS, Temp, 'second');
        Row.Content.ImportStream(InS, 'b.txt');
        Log.NoteMedia(Row.Content.MediaId());
        Row.Modify(true);
        Log.Quiet();
        Row.Get(1);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + '] ');
        Log.Add(' row=' + Log.Which(Row.Content.MediaId()) + ' ');
        Log.Add('stored[' + Format(Row.Content.HasValue(), 0, 2) + ']');
        Assert.AreEqual('am1[11|1] end[01] var[1]  row=2 stored[1]', Log.Get(), 'M_Record_commit');
    end;

    [Test]
    procedure M_Record_commiterr()
    var
        Row: Record "LT MRM Modify";
        New: Record "LT MRM Modify";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
        end;
        Commit();
        Log.Reset2('COMMITERR');
        ClearLastError();
        Row.Get(1);
        Stream(InS, Temp, 'second');
        Row.Content.ImportStream(InS, 'b.txt');
        Log.NoteMedia(Row.Content.MediaId());
        asserterror begin
            Row.Modify(true);
        end;
        Log.Add('E=' + GetLastErrorText() + ' ');
        Log.Quiet();
        Row.Get(1);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + '] ');
        Log.Add(' err=' + GetLastErrorText() + ' row=' + Log.Which(Row.Content.MediaId()) + ' ');
        Log.Add('stored[' + Format(Row.Content.HasValue(), 0, 2) + ']');
        Assert.AreEqual('am1[11|1] E=stop end[11] var[1]  err=stop row=2 stored[1]', Log.Get(), 'M_Record_commiterr');
    end;

    [Test]
    procedure M_RecordRef_none()
    var
        Row: Record "LT MRM Modify";
        New: Record "LT MRM Modify";
        Temp: Record "LT MRM Blob" temporary;
        RecRef: RecordRef;
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
        end;
        Commit();
        Log.Reset2('');
        ClearLastError();
        Row.Get(1);
        Stream(InS, Temp, 'second');
        Row.Content.ImportStream(InS, 'b.txt');
        Log.NoteMedia(Row.Content.MediaId());
        RecRef.GetTable(Row);
        RecRef.Modify(true);
        Log.Quiet();
        Row.Get(1);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + '] ');
        Log.Add(' row=' + Log.Which(Row.Content.MediaId()) + ' ');
        Log.Add('stored[' + Format(Row.Content.HasValue(), 0, 2) + ']');
        Assert.AreEqual('am1[11|1] end[01] var[1]  row=2 stored[1]', Log.Get(), 'M_RecordRef_none');
    end;

    [Test]
    procedure M_RecordRef_err()
    var
        Row: Record "LT MRM Modify";
        New: Record "LT MRM Modify";
        Temp: Record "LT MRM Blob" temporary;
        RecRef: RecordRef;
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
        end;
        Commit();
        Log.Reset2('ERR');
        ClearLastError();
        Row.Get(1);
        Stream(InS, Temp, 'second');
        Row.Content.ImportStream(InS, 'b.txt');
        Log.NoteMedia(Row.Content.MediaId());
        RecRef.GetTable(Row);
        asserterror begin
            RecRef.Modify(true);
        end;
        Log.Add('E=' + GetLastErrorText() + ' ');
        Log.Quiet();
        Row.Get(1);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + '] ');
        Log.Add(' err=' + GetLastErrorText() + ' row=' + Log.Which(Row.Content.MediaId()) + ' ');
        Log.Add('stored[' + Format(Row.Content.HasValue(), 0, 2) + ']');
        Assert.AreEqual('am1[11|1] E=stop end[10] var[1]  err=stop row=1 stored[1]', Log.Get(), 'M_RecordRef_err');
    end;

    [Test]
    procedure M_RecordRef_commit()
    var
        Row: Record "LT MRM Modify";
        New: Record "LT MRM Modify";
        Temp: Record "LT MRM Blob" temporary;
        RecRef: RecordRef;
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
        end;
        Commit();
        Log.Reset2('COMMIT');
        ClearLastError();
        Row.Get(1);
        Stream(InS, Temp, 'second');
        Row.Content.ImportStream(InS, 'b.txt');
        Log.NoteMedia(Row.Content.MediaId());
        RecRef.GetTable(Row);
        RecRef.Modify(true);
        Log.Quiet();
        Row.Get(1);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + '] ');
        Log.Add(' row=' + Log.Which(Row.Content.MediaId()) + ' ');
        Log.Add('stored[' + Format(Row.Content.HasValue(), 0, 2) + ']');
        Assert.AreEqual('am1[11|1] end[01] var[1]  row=2 stored[1]', Log.Get(), 'M_RecordRef_commit');
    end;

    [Test]
    procedure M_RecordRef_commiterr()
    var
        Row: Record "LT MRM Modify";
        New: Record "LT MRM Modify";
        Temp: Record "LT MRM Blob" temporary;
        RecRef: RecordRef;
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
        end;
        Commit();
        Log.Reset2('COMMITERR');
        ClearLastError();
        Row.Get(1);
        Stream(InS, Temp, 'second');
        Row.Content.ImportStream(InS, 'b.txt');
        Log.NoteMedia(Row.Content.MediaId());
        RecRef.GetTable(Row);
        asserterror begin
            RecRef.Modify(true);
        end;
        Log.Add('E=' + GetLastErrorText() + ' ');
        Log.Quiet();
        Row.Get(1);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + '] ');
        Log.Add(' err=' + GetLastErrorText() + ' row=' + Log.Which(Row.Content.MediaId()) + ' ');
        Log.Add('stored[' + Format(Row.Content.HasValue(), 0, 2) + ']');
        Assert.AreEqual('am1[11|1] E=stop end[11] var[1]  err=stop row=2 stored[1]', Log.Get(), 'M_RecordRef_commiterr');
    end;

    [Test]
    procedure M_Page_none()
    var
        Row: Record "LT MRM Modify";
        New: Record "LT MRM Modify";
        Temp: Record "LT MRM Blob" temporary;
        Card: TestPage "LT MRM Card";
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
        end;
        Commit();
        Log.Reset2('');
        ClearLastError();
        Row.Get(1);
        Card.OpenEdit();
        Card.GoToRecord(Row);
        Card.Counter.SetValue(1);
        Card.OK().Invoke();
        Log.Quiet();
        Row.Get(1);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + '] ');
        Log.Add(' row=' + Log.Which(Row.Content.MediaId()) + ' ');
        Log.Add('stored[' + Format(Row.Content.HasValue(), 0, 2) + ']');
        Assert.AreEqual('am1[11|1] end[01] var[1]  row=2 stored[1]', Log.Get(), 'M_Page_none');
    end;

    [Test]
    procedure M_Page_err()
    var
        Row: Record "LT MRM Modify";
        New: Record "LT MRM Modify";
        Temp: Record "LT MRM Blob" temporary;
        Card: TestPage "LT MRM Card";
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
        end;
        Commit();
        Log.Reset2('ERR');
        ClearLastError();
        Row.Get(1);
        Card.OpenEdit();
        Card.GoToRecord(Row);
        Card.Counter.SetValue(1);
        Card.OK().Invoke();
        Log.Quiet();
        Row.Get(1);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + '] ');
        Log.Add(' err=' + GetLastErrorText() + ' row=' + Log.Which(Row.Content.MediaId()) + ' ');
        Log.Add('stored[' + Format(Row.Content.HasValue(), 0, 2) + ']');
        Assert.AreEqual('am1[11|1] end[11] var[1]  err=stop row=2 stored[1]', Log.Get(), 'M_Page_err');
    end;

    [Test]
    procedure M_Page_commit()
    var
        Row: Record "LT MRM Modify";
        New: Record "LT MRM Modify";
        Temp: Record "LT MRM Blob" temporary;
        Card: TestPage "LT MRM Card";
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
        end;
        Commit();
        Log.Reset2('COMMIT');
        ClearLastError();
        Row.Get(1);
        Card.OpenEdit();
        Card.GoToRecord(Row);
        Card.Counter.SetValue(1);
        Card.OK().Invoke();
        Log.Quiet();
        Row.Get(1);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + '] ');
        Log.Add(' row=' + Log.Which(Row.Content.MediaId()) + ' ');
        Log.Add('stored[' + Format(Row.Content.HasValue(), 0, 2) + ']');
        Assert.AreEqual('am1[11|1] end[01] var[1]  row=2 stored[1]', Log.Get(), 'M_Page_commit');
    end;

    [Test]
    procedure M_Page_commiterr()
    var
        Row: Record "LT MRM Modify";
        New: Record "LT MRM Modify";
        Temp: Record "LT MRM Blob" temporary;
        Card: TestPage "LT MRM Card";
        InS: InStream;
        I: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
        end;
        Commit();
        Log.Reset2('COMMITERR');
        ClearLastError();
        Row.Get(1);
        Card.OpenEdit();
        Card.GoToRecord(Row);
        Card.Counter.SetValue(1);
        Card.OK().Invoke();
        Log.Quiet();
        Row.Get(1);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + '] ');
        Log.Add(' err=' + GetLastErrorText() + ' row=' + Log.Which(Row.Content.MediaId()) + ' ');
        Log.Add('stored[' + Format(Row.Content.HasValue(), 0, 2) + ']');
        Assert.AreEqual('am1[11|1] end[11] var[1]  err=stop row=2 stored[1]', Log.Get(), 'M_Page_commiterr');
    end;

    [Test]
    procedure F_Delete_none()
    var
        Row: Record "LT MRM Orphan";
        New: Record "LT MRM Orphan";
        Again: Record "LT MRM Orphan";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Commit();
        Log.Reset2('');
        Row.Get(1);
        Log.Orphans('before');
        Row.Delete(true);
        Log.Orphans('after');
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('orph-before[0 s0 i0] ae1[1 1|1,1] orph-ae1[1 s1 i0] orph-after[0 s0 i0] end[0 0] var[0,0]', Log.Get(), 'F_Delete_none');
    end;

    [Test]
    procedure F_Delete_commiterr()
    var
        Row: Record "LT MRM Orphan";
        New: Record "LT MRM Orphan";
        Again: Record "LT MRM Orphan";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Commit();
        Log.Reset2('COMMITERR');
        Row.Get(1);
        Log.Orphans('before');
        asserterror Row.Delete(true);
        Log.Add('E=' + GetLastErrorText() + ' ');
        Log.Orphans('after');
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('orph-before[0 s0 i0] ae1[1 1|1,1] orph-ae1[1 s1 i0] E=stop orph-after[1 s1 i0] end[1 1] var[1,1]', Log.Get(), 'F_Delete_commiterr');
    end;

    [Test]
    procedure F_DeleteAll_none()
    var
        Row: Record "LT MRM Orphan";
        New: Record "LT MRM Orphan";
        Again: Record "LT MRM Orphan";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Commit();
        Log.Reset2('');
        Row.Get(1);
        Log.Orphans('before');
        Row.DeleteAll(true);
        Log.Orphans('after');
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('orph-before[00 s0 i0 s0 i0] ae1[11 1 1|1,1] orph-ae1[10 s1 i0 s0 i0] ae2[11 1 1|1,1] orph-ae2[11 s1 i0 s1 i0] orph-after[00 s0 i0 s1 i0] end[00 0 1] var[0,0]', Log.Get(), 'F_DeleteAll_none');
    end;

    [Test]
    procedure F_DeleteAll_commiterr()
    var
        Row: Record "LT MRM Orphan";
        New: Record "LT MRM Orphan";
        Again: Record "LT MRM Orphan";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 2 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Commit();
        Log.Reset2('COMMITERR');
        Row.Get(1);
        Log.Orphans('before');
        asserterror Row.DeleteAll(true);
        Log.Add('E=' + GetLastErrorText() + ' ');
        Log.Orphans('after');
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('orph-before[00 s0 i0 s0 i0] ae1[11 1 1|1,1] orph-ae1[10 s1 i0 s0 i0] E=stop orph-after[10 s1 i0 s0 i0] end[11 1 1] var[1,1]', Log.Get(), 'F_DeleteAll_commiterr');
    end;

    [Test]
    procedure H_DropMedia()
    var
        Row: Record "LT MRM Drop";
        New: Record "LT MRM Drop";
        Again: Record "LT MRM Drop";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(New);
        New."No." := 2;
        New.Content := Row.Content;
        New.Insert();
        Log.Reset2('DROPMEDIA');
        Row.Delete(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        if Again.Get(2) then
                    Log.Add('row2[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[1 1|1,1] dr2[0 1|0,0] end[0 0] var[0,0] row2[0,0]', Log.Get(), 'H_DropMedia');
    end;

    [Test]
    procedure H_DropMedia_DeleteAll()
    var
        Row: Record "LT MRM Drop";
        New: Record "LT MRM Drop";
        Again: Record "LT MRM Drop";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(New);
        New."No." := 2;
        New.Content := Row.Content;
        New.Insert();
        Log.Reset2('DROPMEDIA');
        Row.SetRange("No.", 1);
        Row.DeleteAll(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        if Again.Get(2) then
                    Log.Add('row2[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[1 1|1,1] dr2[0 1|0,0] end[0 0] var[0,0] row2[0,0]', Log.Get(), 'H_DropMedia_DeleteAll');
    end;

    [Test]
    procedure H_DropSet()
    var
        Row: Record "LT MRM Drop";
        New: Record "LT MRM Drop";
        Again: Record "LT MRM Drop";
        Temp: Record "LT MRM Blob" temporary;
        InS: InStream;
        I: Integer;
        J: Integer;
    begin
        Log.Reset('');
        Row.Reset();
        Row.DeleteAll();
        Log.Reset('');
        for I := 1 to 1 do begin
            Clear(New);
            New."No." := I;
            Stream(InS, Temp, 'Content' + Format(I));
            New.Content.ImportStream(InS, 'a.txt');
            New.Insert();
            Log.NoteMedia(New.Content.MediaId());
            for J := 1 to 1 do begin
                Stream(InS, Temp, 'Pics' + Format(I) + '-' + Format(J));
                New.Pics.ImportStream(InS, 'p');
            end;
            New.Modify();
            for J := 1 to New.Pics.Count() do
                Log.NoteSetItem(I, 0, New.Pics.MediaId(), New.Pics.Item(J));
        end;
        Row.Get(1);
        Clear(New);
        New."No." := 2;
        New.Pics := Row.Pics;
        New.Insert();
        Log.Reset2('DROPSET');
        Row.Delete(true);
        Log.Add('end[' + Log.Rows() + '] var[' + Format(Row.Content.HasValue(), 0, 2) + ',' + Format(Row.Pics.Count()) + '] ');
        if Again.Get(1) then
                    Log.Add('row1[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        if Again.Get(2) then
                    Log.Add('row2[' + Format(Again.Content.HasValue(), 0, 2) + ',' + Format(Again.Pics.Count()) + '] ');
        Assert.AreEqual('ae1[1 1|1,1] dr2[1 0|0,0] end[0 0] var[0,0] row2[0,0]', Log.Get(), 'H_DropSet');
    end;
}
