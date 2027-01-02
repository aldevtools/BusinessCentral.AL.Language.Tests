// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/recordref/recordref-isdirty-method
// Scope: in-scope
// Fixtures used: self-contained table 90222, test codeunit 90223
// Probe: measured with a standalone app on BC 27.5, 28.5 and 29.0.
// Facts: IsDirty on a table with Blob, Media and MediaSet fields. A Blob that holds content counts as changed once CalcFields (or SetAutoCalcFields, or
// FieldRef.CalcField) loaded it, also when nothing wrote to it. A loaded empty Blob does not count, and Get alone, HasValue and CreateInStream load nothing.
// Modify, Get and Find reset it. RecordRef.GetTable gives the same answer as Record.IsDirty on BC 29 (a "!" in a string below would mark a difference).
// BC versions: 27.5, 28.5, 29.0 equal, except nocalc_txt_back and media_empty_cleared (Yes on the 27 series)
table 90222 "LT RDB Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "Code"; Code[10]) { }
        field(2; Data; Blob) { }
        field(3; Data2; Blob) { }
        field(4; Txt; Text[30]) { }
        field(5; Pic; Media) { }
        field(6; Pics; MediaSet) { }
    }

    keys { key(PK; "Code") { Clustered = true; } }
}

codeunit 90223 "LT RDB Blob IsDirty"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        Log: Text;

    local procedure YN(B: Boolean): Text
    begin
        if B then
            exit('Y');
        exit('N');
    end;

    local procedure Obs(Name: Text; var Row: Record "LT RDB Row")
    var
        RecRef: RecordRef;
        Mark: Text;
    begin
#if BC29PLUS
        Mark := YN(Row.IsDirty());
#endif
        RecRef.GetTable(Row);
        if (Mark <> '') and (Mark <> YN(RecRef.IsDirty())) then
            Mark := '!'
        else
            Mark := '';
        Log += Name + '=' + YN(RecRef.IsDirty()) + Mark + ' ';
    end;

    local procedure ObsRef(Name: Text; var RecRef: RecordRef)
    begin
        Log += Name + '=' + YN(RecRef.IsDirty()) + ' ';
    end;

    local procedure Check(Expected: Text)
    begin
        Assert.AreEqual(Expected, Log.TrimEnd(), 'IsDirty per step');
    end;

    local procedure WriteData(var Row: Record "LT RDB Row"; Content: Text)
    var
        OutStr: OutStream;
    begin
        Clear(Row.Data);
        Row.Data.CreateOutStream(OutStr);
        OutStr.WriteText(Content);
    end;

    local procedure Seed(C1: Text; C2: Text)
    var
        Row: Record "LT RDB Row";
        OutStr: OutStream;
    begin
        Row.DeleteAll();
        Row.Code := 'A';
        Row.Txt := 't';
        if C1 <> '' then
            WriteData(Row, C1);
        if C2 <> '' then begin
            Row.Data2.CreateOutStream(OutStr);
            OutStr.WriteText(C2);
        end;
        Row.Insert();
    end;

    local procedure Fresh(var Row: Record "LT RDB Row"; C1: Text)
    var
        Blank: Record "LT RDB Row";
    begin
        Seed(C1, '');
        Row := Blank;
        Row.Get('A');
    end;

    [Test]
    procedure IsDirty_Blob_Loading()
    var
        Row: Record "LT RDB Row";
        InStr: InStream;
    begin
        Log := '';
        Fresh(Row, 'abc');
        Obs('get', Row);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Obs('calc', Row);
        Obs('calc_asked_again', Row);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Row.CalcFields(Data);
        Obs('calc_twice', Row);
        Fresh(Row, 'abc');
        if Row.Data.HasValue() then;
        Obs('hasvalue', Row);
        Fresh(Row, 'abc');
        Row.Data.CreateInStream(InStr);
        Obs('instream_nocalc', Row);
        Seed('abc', '');
        Clear(Row);
        Row.SetAutoCalcFields(Data);
        Row.Get('A');
        Obs('autocalc_get', Row);
        Seed('abc', '');
        Clear(Row);
        Row.SetAutoCalcFields(Data);
        Row.FindFirst();
        Obs('autocalc_find', Row);
        Seed('abc', '');
        Clear(Row);
        Row.FindFirst();
        Row.CalcFields(Data);
        Obs('find_calc', Row);
        Check('get=N calc=Y calc_asked_again=Y calc_twice=Y hasvalue=N instream_nocalc=N autocalc_get=Y autocalc_find=Y find_calc=Y');
    end;

    [Test]
    procedure IsDirty_Blob_Writes()
    var
        Row: Record "LT RDB Row";
        OutStr: OutStream;
    begin
        Log := '';
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        WriteData(Row, 'abc');
        Obs('calc_write_same', Row);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        WriteData(Row, 'abcd');
        Obs('calc_write_other', Row);
        Fresh(Row, 'abc');
        WriteData(Row, 'abc');
        Obs('write_same_nocalc', Row);
        Fresh(Row, 'abc');
        WriteData(Row, 'abcd');
        Obs('write_other_nocalc', Row);
        Fresh(Row, 'abc');
        Clear(Row.Data);
        Obs('clear_nocalc', Row);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Clear(Row.Data);
        Obs('calc_clear', Row);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Row.Txt := 'u';
        Row.Txt := 't';
        Obs('calc_txt_back', Row);
        Fresh(Row, 'abc');
        Row.Data.CreateOutStream(OutStr);
        Obs('outstream_nowrite', Row);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Row.Data.CreateOutStream(OutStr);
        Obs('calc_outstream_nowrite', Row);
        Fresh(Row, 'abc');
        Row.Init();
        Obs('nocalc_init', Row);
        Check('calc_write_same=Y calc_write_other=Y write_same_nocalc=Y write_other_nocalc=Y clear_nocalc=Y calc_clear=Y calc_txt_back=Y outstream_nowrite=N calc_outstream_nowrite=Y nocalc_init=Y');
    end;

    [Test]
    procedure IsDirty_NoBlobLoaded_FieldSetBack()
    var
        Row: Record "LT RDB Row";
    begin
        Log := '';
        Fresh(Row, 'abc');
        Row.Txt := 'u';
        Row.Txt := 't';
        Obs('nocalc_txt_back', Row);
        Seed('', '');
        Row.Get('A');
        Clear(Row.Pic);
        Obs('media_empty_cleared', Row);
#if BC28PLUS
        Check('nocalc_txt_back=N media_empty_cleared=N');
#else
        Check('nocalc_txt_back=Y media_empty_cleared=Y');
#endif
    end;

    [Test]
    procedure IsDirty_Blob_EmptyStored()
    var
        Row: Record "LT RDB Row";
        OutStr: OutStream;
    begin
        Log := '';
        Fresh(Row, '');
        Obs('get', Row);
        Fresh(Row, '');
        Row.CalcFields(Data);
        Obs('calc', Row);
        Fresh(Row, '');
        WriteData(Row, 'abc');
        Obs('write_nocalc', Row);
        Fresh(Row, '');
        Row.CalcFields(Data);
        WriteData(Row, 'abc');
        Obs('calc_write', Row);
        Fresh(Row, '');
        WriteData(Row, 'abc');
        Clear(Row.Data);
        Obs('write_clear', Row);
        Fresh(Row, '');
        Row.Data.CreateOutStream(OutStr);
        Obs('outstream_nowrite', Row);
        Fresh(Row, '');
        Clear(Row.Data);
        Obs('clear', Row);
        Fresh(Row, '');
        Row.CalcFields(Data);
        Clear(Row.Data);
        Obs('calc_clear', Row);
        Seed('', '');
        Clear(Row);
        Row.SetAutoCalcFields(Data);
        Row.Get('A');
        Obs('autocalc_get', Row);
        Check('get=N calc=N write_nocalc=Y calc_write=Y write_clear=Y outstream_nowrite=N clear=N calc_clear=N autocalc_get=N');
    end;

    [Test]
    procedure IsDirty_Blob_TwoBlobs()
    var
        Row: Record "LT RDB Row";
    begin
        Log := '';
        Seed('abc', 'xyz');
        Row.Get('A');
        Row.CalcFields(Data);
        Obs('both_stored_calc_first', Row);
        Clear(Row);
        Row.Get('A');
        Row.CalcFields(Data2);
        Obs('both_stored_calc_second', Row);
        Clear(Row);
        Row.Get('A');
        Row.CalcFields(Data, Data2);
        Obs('both_stored_calc_both', Row);
        Seed('', 'xyz');
        Clear(Row);
        Row.Get('A');
        Row.CalcFields(Data);
        Obs('empty_first_calc_empty', Row);
        Row.CalcFields(Data2);
        Obs('then_calc_content', Row);
        Check('both_stored_calc_first=Y both_stored_calc_second=Y both_stored_calc_both=Y empty_first_calc_empty=N then_calc_content=Y');
    end;

    [Test]
    procedure IsDirty_Blob_ModifyGetCopy()
    var
        Row: Record "LT RDB Row";
        Other: Record "LT RDB Row";
        Blank: Record "LT RDB Row";
        RecRef: RecordRef;
    begin
        Log := '';
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Row.Modify();
        Obs('calc_modify', Row);
        Row.CalcFields(Data);
        Obs('calc_modify_calc', Row);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Row.Txt := 'u';
        Row.Modify();
        Obs('calc_txt_modify', Row);
        Fresh(Row, 'abc');
        WriteData(Row, 'abcd');
        Row.Modify();
        Obs('write_modify', Row);
        Row.CalcFields(Data);
        Obs('write_modify_calc', Row);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Row.Get('A');
        Obs('calc_get', Row);
        Row.CalcFields(Data);
        Obs('calc_get_calc', Row);
        Fresh(Row, 'abc');
        WriteData(Row, 'abcd');
        Row.Get('A');
        Obs('write_get', Row);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Clear(Row.Data);
        Row.Modify();
        Obs('calc_clear_modify', Row);
        Row.CalcFields(Data);
        Obs('calc_clear_modify_calc', Row);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Other := Blank;
        Other := Row;
        Obs('calc_assign_target', Other);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Clear(Other);
        Other.Copy(Row);
        Obs('calc_copy_target', Other);
        Fresh(Row, 'abc');
        Clear(Other);
        Other.Copy(Row);
        Obs('nocalc_copy_target', Other);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Clear(Other);
        Other.TransferFields(Row);
        Obs('calc_transfer_target', Other);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        RecRef.GetTable(Row);
        Clear(Other);
        RecRef.SetTable(Other);
        Obs('calc_gettable_settable', Other);
        Fresh(Row, 'abc');
        RecRef.GetTable(Row);
        Clear(Other);
        RecRef.SetTable(Other);
        Obs('nocalc_gettable_settable', Other);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Row.Init();
        Obs('calc_init', Row);
        Fresh(Row, 'abc');
        Row.CalcFields(Data);
        Clear(Row);
        Obs('calc_clear_record', Row);
        Check('calc_modify=N calc_modify_calc=Y calc_txt_modify=N write_modify=N write_modify_calc=Y calc_get=N calc_get_calc=Y write_get=N calc_clear_modify=N calc_clear_modify_calc=N calc_assign_target=Y calc_copy_target=Y nocalc_copy_target=N calc_transfer_target=Y calc_gettable_settable=Y nocalc_gettable_settable=N calc_init=Y calc_clear_record=N');
    end;

    [Test]
    procedure IsDirty_Blob_StoredRowChangedByOther()
    var
        Row: Record "LT RDB Row";
        Other: Record "LT RDB Row";
    begin
        Log := '';
        Fresh(Row, 'abc');
        Other.Get('A');
        WriteData(Other, 'zzz');
        Other.Modify();
        Row.CalcFields(Data);
        Obs('stale_calc_after_other', Row);
        Fresh(Row, '');
        Other.Get('A');
        WriteData(Other, 'zzz');
        Other.Modify();
        Row.CalcFields(Data);
        Obs('empty_read_other_fills', Row);
        Check('stale_calc_after_other=Y empty_read_other_fills=Y');
    end;

    [Test]
    procedure IsDirty_Blob_NewRecord()
    var
        Row: Record "LT RDB Row";
    begin
        Log := '';
        Row.DeleteAll();
        Clear(Row);
        Row.Init();
        Obs('init', Row);
        Row.Code := 'N';
        Obs('code_set', Row);
        Clear(Row);
        WriteData(Row, 'abc');
        Obs('blob_written', Row);
        Clear(Row);
        WriteData(Row, 'abc');
        Clear(Row.Data);
        Obs('blob_written_cleared', Row);
        Clear(Row);
        Row.Code := 'N';
        WriteData(Row, 'abc');
        Row.Insert();
        Obs('after_insert', Row);
        Row.CalcFields(Data);
        Obs('after_insert_calc', Row);
        Row.DeleteAll();
        Clear(Row);
        Row.Code := 'M';
        Row.Insert();
        Obs('insert_empty', Row);
        Row.CalcFields(Data);
        Obs('insert_empty_calc', Row);
        Check('init=N code_set=Y blob_written=Y blob_written_cleared=Y after_insert=N after_insert_calc=Y insert_empty=N insert_empty_calc=N');
    end;

    [Test]
    procedure IsDirty_Blob_Temporary()
    var
        Row: Record "LT RDB Row" temporary;
    begin
        Log := '';
        Row.Code := 'A';
        WriteData(Row, 'abc');
        Row.Insert();
        Obs('after_insert', Row);
        Clear(Row.Data);
        Row.Get('A');
        Obs('get', Row);
        Row.CalcFields(Data);
        Obs('get_calc', Row);
        Row.Get('A');
        WriteData(Row, 'abc');
        Obs('write_same', Row);
        Row.Get('A');
        WriteData(Row, 'abcd');
        Obs('write_other', Row);
        Row.DeleteAll();
        Clear(Row);
        Row.Code := 'B';
        Row.Insert();
        Row.Get('B');
        Obs('empty_get', Row);
        Row.CalcFields(Data);
        Obs('empty_get_calc', Row);
        Check('after_insert=N get=N get_calc=Y write_same=Y write_other=Y empty_get=N empty_get_calc=N');
    end;

    [Test]
    procedure IsDirty_Blob_RecordRefOwnReads()
    var
        Row: Record "LT RDB Row";
        RecRef: RecordRef;
        Ref2: RecordRef;
        FldRef: FieldRef;
    begin
        Log := '';
        Seed('abc', '');
        RecRef.Open(Database::"LT RDB Row");
        RecRef.FindFirst();
        ObsRef('find', RecRef);
        FldRef := RecRef.Field(2);
        FldRef.CalcField();
        ObsRef('find_calcfield', RecRef);
        Ref2 := RecRef.Duplicate();
        ObsRef('duplicate', Ref2);
        Ref2 := RecRef;
        ObsRef('assigned_ref', Ref2);
        RecRef.Modify();
        ObsRef('modify', RecRef);
        RecRef.FindFirst();
        ObsRef('find_again', RecRef);
        RecRef.Close();
        RecRef.Open(Database::"LT RDB Row");
        RecRef.SetAutoCalcFields(2);
        RecRef.FindFirst();
        ObsRef('autocalc_find', RecRef);
        RecRef.SetTable(Row);
        Obs('autocalc_settable', Row);
        RecRef.Close();
        RecRef.Open(Database::"LT RDB Row");
        RecRef.FindFirst();
        RecRef.SetTable(Row);
        Obs('find_settable', Row);
        Row.CalcFields(Data);
        RecRef.GetTable(Row);
        ObsRef('settable_calc_gettable', RecRef);
        RecRef.Close();
        Row.Get('A');
        RecRef.GetTable(Row);
        FldRef := RecRef.Field(2);
        FldRef.CalcField();
        ObsRef('gettable_then_calcfield', RecRef);
        Seed('', '');
        RecRef.Close();
        RecRef.Open(Database::"LT RDB Row");
        RecRef.FindFirst();
        FldRef := RecRef.Field(2);
        FldRef.CalcField();
        ObsRef('empty_find_calcfield', RecRef);
        Seed('abc', 'xyz');
        RecRef.Close();
        RecRef.Open(Database::"LT RDB Row");
        RecRef.FindFirst();
        FldRef := RecRef.Field(3);
        FldRef.CalcField();
        ObsRef('calcfield_second', RecRef);
        Check('find=N find_calcfield=Y duplicate=Y assigned_ref=Y modify=N find_again=N autocalc_find=Y autocalc_settable=Y find_settable=N settable_calc_gettable=Y gettable_then_calcfield=Y empty_find_calcfield=N calcfield_second=Y');
    end;

    local procedure ImportPic(var Row: Record "LT RDB Row"; IntoSet: Boolean)
    var
        Src: Record "LT RDB Row";
        OutStr: OutStream;
        InStr: InStream;
    begin
        Src.Data.CreateOutStream(OutStr);
        OutStr.WriteText('picture');
        Src.Data.CreateInStream(InStr);
        if IntoSet then
            Row.Pics.ImportStream(InStr, 'p')
        else
            Row.Pic.ImportStream(InStr, 'p');
    end;

    [Test]
    procedure IsDirty_MediaAndMediaSet()
    var
        Row: Record "LT RDB Row";
    begin
        Log := '';
        Seed('', '');
        Row.Get('A');
        ImportPic(Row, false);
        Obs('media_import', Row);
        Row.Modify();
        Obs('media_modify', Row);
        Clear(Row);
        Row.Get('A');
        Obs('media_stored_get', Row);
        Clear(Row.Pic);
        Obs('media_cleared', Row);
        Seed('', '');
        Row.Get('A');
        ImportPic(Row, true);
        Obs('mediaset_import', Row);
        Row.Modify();
        Clear(Row);
        Row.Get('A');
        Obs('mediaset_stored_get', Row);
        Clear(Row.Pics);
        Obs('mediaset_cleared', Row);
        Row.DeleteAll();
        Clear(Row);
        Row.Code := 'N';
        Obs('new_nomedia', Row);
        ImportPic(Row, false);
        Obs('new_media', Row);
        Check('media_import=Y media_modify=N media_stored_get=N media_cleared=Y mediaset_import=Y mediaset_stored_get=N mediaset_cleared=Y new_nomedia=Y new_media=Y');
    end;
}
