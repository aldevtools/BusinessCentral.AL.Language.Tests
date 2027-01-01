codeunit 97700 "LT MRM Log"
{
    SingleInstance = true;

    var
        Noted: List of [Guid];
        SetIds: Dictionary of [Text, Guid];
        Items: Dictionary of [Text, List of [Guid]];
        Keys: List of [Text];
        Text: TextBuilder;
        Mode: Code[20];
        Silent: Boolean;

    procedure Reset(NewMode: Code[20])
    begin
        Clear(Noted);
        Clear(SetIds);
        Clear(Items);
        Clear(Keys);
        Text.Clear();
        Mode := NewMode;
        Silent := false;
    end;

    procedure Reset2(NewMode: Code[20])
    begin
        Text.Clear();
        Mode := NewMode;
    end;

    procedure Which(Id: Guid): Text
    begin
        exit(Format(Noted.IndexOf(Id)));
    end;

    procedure Quiet()
    begin
        Silent := true;
        Mode := '';
    end;

    procedure NoteMedia(Id: Guid)
    begin
        Noted.Add(Id);
    end;

    procedure NoteSetItem(RowNo: Integer; Field: Integer; SetId: Guid; ItemId: Guid)
    var
        K: Text;
        L: List of [Guid];
    begin
        K := Format(RowNo) + '.' + Format(Field);
        if not Keys.Contains(K) then begin
            Keys.Add(K);
            SetIds.Add(K, SetId);
            Items.Add(K, L);
        end;
        if not Items.Get(K).Contains(ItemId) then
            Items.Get(K).Add(ItemId);
    end;

    procedure NoteItem(RowNo: Integer; ItemId: Guid)
    begin
        if not Items.Get(Format(RowNo) + '.0').Contains(ItemId) then
            Items.Get(Format(RowNo) + '.0').Add(ItemId);
    end;

    procedure Get(): Text
    begin
        exit(Text.ToText().TrimEnd());
    end;

    procedure Add(Value: Text)
    begin
        Text.Append(Value);
    end;

    // Tenant Media rows: one digit per noted media. Then per noted set: items that exist, dot, Tenant Media Set rows.
    procedure Rows(): Text
    var
        TenantMedia: Record "Tenant Media";
        Result: Text;
        K: Text;
        Id: Guid;
        N: Integer;
    begin
        foreach Id in Noted do
            if TenantMedia.Get(Id) then
                Result += '1'
            else
                Result += '0';
        foreach K in Keys do begin
            N := 0;
            foreach Id in Items.Get(K) do
                if TenantMedia.Get(Id) then
                    N += 1;
            Result += ' ' + Format(N);
        end;
        exit(Result);
    end;

    procedure At(Point: Text; No: Integer; State: Text)
    begin
        if not Silent then
            Add(Point + Format(No) + '[' + Rows() + '|' + State + '] ');
    end;

    procedure Orphans(Point: Text)
    var
        MediaOrphans: List of [Guid];
        SetOrphans: List of [Guid];
        K: Text;
        Id: Guid;
        Result: Text;
    begin
        MediaOrphans := Media.FindOrphans();
        SetOrphans := MediaSet.FindOrphans();
        foreach Id in Noted do
            Result += Format(MediaOrphans.Contains(Id), 0, 2);
        foreach K in Keys do begin
            Result += ' s' + Format(SetOrphans.Contains(SetIds.Get(K)), 0, 2) + ' i';
            foreach Id in Items.Get(K) do
                Result += Format(MediaOrphans.Contains(Id), 0, 2);
        end;
        Add('orph-' + Point + '[' + Result + '] ');
    end;

    local procedure AfterModifyFollow()
    begin
        if (Mode = 'COMMIT') or (Mode = 'COMMITERR') then
            Commit();
        if (Mode = 'ERR') or (Mode = 'COMMITERR') then
            Error('stop');
    end;

    local procedure OrphanFollow(No: Integer)
    begin
        Orphans('ae' + Format(No));
        if Mode = 'COMMITERR' then begin
            Commit();
            Error('stop');
        end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM Two Media", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent0(var Rec: Record "LT MRM Two Media")
    begin
        At('ae', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Other.HasValue(), 0, 2));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM Two Sets", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent1(var Rec: Record "LT MRM Two Sets")
    begin
        At('ae', Rec."No.", Format(Rec.Pics.Count()) + ',' + Format(Rec.More.Count()));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM Set Only", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent2(var Rec: Record "LT MRM Set Only")
    begin
        At('ae', Rec."No.", Format(Rec.Pics.Count()));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM Modify", 'OnAfterModifyEvent', '', false, false)]
    local procedure OnAfterModifyEvent3(var Rec: Record "LT MRM Modify")
    begin
        At('am', Rec."No.", Format(Rec.Content.HasValue(), 0, 2));
        AfterModifyFollow();
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM Orphan", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent4(var Rec: Record "LT MRM Orphan")
    begin
        At('ae', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
        OrphanFollow(Rec."No.");
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM Drop", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent5(var Rec: Record "LT MRM Drop")
    var
        Other: Record "LT MRM Drop";
    begin
        At('ae', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
        if (Rec."No." = 1) and (Mode <> '') then
            if Other.Get(2) then begin
                if Mode = 'DROPMEDIA' then
                    Clear(Other.Content)
                else
                    Clear(Other.Pics);
                Other.Modify();
                At('dr', Other."No.", Format(Other.Content.HasValue(), 0, 2) + ',' + Format(Other.Pics.Count()));
            end;
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM D 01", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent6(var Rec: Record "LT MRM D 01")
    begin
        At('ae', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM D 02", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent7(var Rec: Record "LT MRM D 02")
    begin
        At('ae', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM D 03", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent8(var Rec: Record "LT MRM D 03")
    begin
        At('ae', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM D 04", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent9(var Rec: Record "LT MRM D 04")
    begin
        At('ae', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM D 05", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent10(var Rec: Record "LT MRM D 05")
    begin
        At('ae', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM D 06", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent11(var Rec: Record "LT MRM D 06")
    begin
        At('ae', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM D 07", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent12(var Rec: Record "LT MRM D 07")
    begin
        At('ae', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM D 09", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteEvent13(var Rec: Record "LT MRM D 09")
    begin
        At('be', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM D 17", 'OnBeforeDeleteEvent', '', false, false)]
    local procedure OnBeforeDeleteEvent14(var Rec: Record "LT MRM D 17")
    begin
        At('be', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;

    [EventSubscriber(ObjectType::Table, Database::"LT MRM D 18", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnAfterDeleteEvent15(var Rec: Record "LT MRM D 18")
    begin
        At('ae', Rec."No.", Format(Rec.Content.HasValue(), 0, 2) + ',' + Format(Rec.Pics.Count()));
    end;
}
