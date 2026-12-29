// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-json-files
// Scope: in-scope
// Fixtures used: Probe Observer (69160); the fixture apps tests/al-language-subcell-* (objects 64900..64914).
// Probe: al-runner PR 10138 review round 4, finding HIGH 2. The order in which the subscribers of one event run across apps, for
//   combined sets of Microsoft platform apps and corpus apps. The corpus fixture apps tests/al-language-subcell-* come in three forms
//   (Z: `platform` and `application` set, empty dependency list; P: plain, declares System Application and Base Application;
//   E: `platform` and `application` set, declares System Application and an anchor app); their app ids start with 10, 20, 50, 70,
//   a0, e0 and f8, on both sides of Base Application's id (437dbf0e), System Application's (63ca2fa4) and Business Foundation's
//   (f3552374). Manual subscribers (EventSubscriberInstance = Manual) of four more corpus apps (ids 30, 80, c0, fc) and of Base
//   Application are bound and unbound. Five events, each with its own set of subscribers (see the fixtures' headers):
//     T  Upgrade Tag.OnGetPerCompanyUpgradeTags   System Application, Business Foundation, Base Application; corpus Z1 P1 Z2 E1 Z3 P2 Z4
//     D  Upgrade Tag.OnGetPerDatabaseUpgradeTags  System Application, Base Application;                     corpus Z1 Z4
//     S  Item Tracking Doc. Management.OnAfterTableSignFactor  Base Application;                            corpus Z1 P1 Z2 E1
//     P  User Settings.OnGetSettingsPageID        no Microsoft subscriber;                                  corpus Z1 P1 Z2 E1
//     M  Data Upgrade Mgt.OnIsUpgradeInProgress   no automatic Microsoft subscriber (Base Application's manual one, codeunit 9901);  corpus Z1
//   The tag events carry a list: every corpus subscriber adds its tag; a subscriber in this app (the last app, it depends on all the
//   fixtures) renders the final list: the corpus tags in list order, the known Microsoft tags in list order (a and b System
//   Application, f Business Foundation, x and y Base Application on T; a System Application and n Base Application on D) and
//   whether every Microsoft tag is before the first corpus tag. Tags of other corpus apps in the job (the xapp apps) are not
//   rendered. Event S carries an integer: a subscriber multiplies it by 10 and adds its digit (Z1 1, P1 2, Z2 3, E1 4, manual MA 5,
//   MB 6, MC 7, MD 8); Base Application's subscriber sets -1 for Posted Assembly Line and does nothing for Warehouse Employee, so the
//   result tells the order of the subscribers. Event P is the same with the page id Page::"User Settings" replaced by 0 first. Event M
//   carries a boolean: a subscriber records the value it received, Base Application's manual subscriber sets it true.
// Facts (BC 27.5, 28.5 and 29.0 as standalone apps, identical on all three):
//   - every Microsoft subscriber runs before every corpus subscriber, for the automatic ones and for the manual ones, whatever the
//     corpus app's id (below or above the Microsoft ids), dependency form or number of apps (1 to 7 corpus apps, 1 to 3 Microsoft apps).
//   - among the Microsoft apps on T: System Application (b, a), then Business Foundation (f), then Base Application (x, y).
//   - the corpus apps run in ascending app id; the order in which manual subscribers are bound does not matter (bound MA..MD in either
//     order give the same order); a manual subscriber runs only while bound, in the same id order as the automatic ones.
//   - a manual subscriber of Base Application runs before the corpus subscribers of the event too (M).
//   - an event no Microsoft app subscribes to (P): the corpus subscribers alone, in ascending app id.
// BC versions: 27 - 29

codeunit 64941 "OB Capture"
{
    SingleInstance = true;

    var
        TagsT: Text;
        TagsD: Text;

    procedure TakeT(): Text
    var
        Result: Text;
    begin
        Result := TagsT;
        TagsT := '';
        exit(Result);
    end;

    procedure TakeD(): Text
    var
        Result: Text;
    begin
        Result := TagsD;
        TagsD := '';
        exit(Result);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Upgrade Tag", 'OnGetPerCompanyUpgradeTags', '', false, false)]
    local procedure OnT(var PerCompanyUpgradeTags: List of [Code[250]])
    begin
        TagsT := Render(PerCompanyUpgradeTags);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Upgrade Tag", 'OnGetPerDatabaseUpgradeTags', '', false, false)]
    local procedure OnD(var PerDatabaseUpgradeTags: List of [Code[250]])
    begin
        TagsD := Render(PerDatabaseUpgradeTags);
    end;

    local procedure Render(Tags: List of [Code[250]]): Text
    var
        Tag: Code[250];
        Corpus: Text;
        Known: Text;
        I: Integer;
        FirstCorpus: Integer;
        LastKnown: Integer;
        Letter: Text;
        First: Text;
    begin
        foreach Tag in Tags do begin
            I += 1;
            if CopyStr(Tag, 1, 2) = 'OB' then begin
                if FirstCorpus = 0 then
                    FirstCorpus := I;
                Corpus += Tag + ';';
            end else begin
                Letter := LetterOf(Tag);
                if Letter <> '' then begin
                    LastKnown := I;
                    if StrPos(Known, Letter) = 0 then
                        Known += Letter;
                end;
            end;
        end;
        if FirstCorpus = 0 then
            First := 'no corpus tag'
        else
            if LastKnown < FirstCorpus then
                First := 'platform first'
            else
                First := 'platform not first';
        exit('corpus=' + Corpus + ' known=' + Known + ' ' + First);
    end;

    local procedure LetterOf(Tag: Code[250]): Text
    begin
        case Tag of
            'MS-345417-UPGRADETAGSINITIALZIED-20200303':
                exit('a');
            'MS-427843-MOVEUSERLOGIN-03032022':
                exit('b');
            'MS-471519-ADDIMPLEMENTATIONEXTENSIBILITY-20231206':
                exit('f');
            '284963-TIMEREGISTRATIONAPI-READONLY-20181010':
                exit('x');
            'MS-311677-STANDARDSALESCODE-20190517':
                exit('y');
            'MS-287563-NEWISVPLANSADDED-20181105':
                exit('n');
        end;
        exit('');
    end;
}

codeunit 64940 "OB Order Tests"
{
    Subtype = Test;

    local procedure RaiseTags(var T: Text; var D: Text)
    var
        Capture: Codeunit "OB Capture";
        UpgradeTag: Codeunit "Upgrade Tag";
    begin
        Capture.TakeT();
        Capture.TakeD();
        UpgradeTag.SetAllUpgradeTags();
        T := Capture.TakeT();
        D := Capture.TakeD();
    end;

    local procedure RaiseSign(TableNo: Integer): Text
    var
        ItemTrackingDocManagement: Codeunit "Item Tracking Doc. Management";
    begin
        exit(Format(ItemTrackingDocManagement.TableSignFactor(TableNo)));
    end;

    local procedure RaiseSettings(): Text
    var
        UserSettings: Codeunit "User Settings";
    begin
        exit(Format(UserSettings.GetPageId()));
    end;

    local procedure RaiseUpgrade(): Text
    var
        Z1: Codeunit "OB Z1 Sub";
        DataUpgradeMgt: Codeunit "Data Upgrade Mgt.";
    begin
        Z1.ClearSeen();
        DataUpgradeMgt.IsUpgradeInProgress();
        exit(Z1.Seen());
    end;

    local procedure Tags(Name: Text; Observer: Codeunit "Probe Observer")
    var
        T: Text;
        D: Text;
    begin
        RaiseTags(T, D);
        Observer.Observe(Name + ' T', T);
        Observer.Observe(Name + ' D', D);
    end;

    [Test]
    procedure Automatic_Tags_ThreeAndTwoPlatformApps()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Tags('automatic', Observer);
        Observer.Expect('automatic T', 'corpus=OBZ1;OBP1;OBZ2;OBE1;OBZ3;OBP2;OBZ4; known=bafxy platform first');
        Observer.Expect('automatic D', 'corpus=OBZ1;OBZ4; known=an platform first');
        Observer.Verify();
    end;

    [Test]
    procedure Automatic_Sign_OnePlatformApp()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('sign posted assembly line', RaiseSign(Database::"Posted Assembly Line"));
        Observer.Observe('sign warehouse employee', RaiseSign(Database::"Warehouse Employee"));
        Observer.Expect('sign posted assembly line', '-8766');
        Observer.Expect('sign warehouse employee', '1234');
        Observer.Verify();
    end;

    [Test]
    procedure Automatic_Upgrade_NoPlatformSubscriber()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('Z1 saw', RaiseUpgrade());
        Observer.Expect('Z1 saw', 'F');
        Observer.Verify();
    end;

    [Test]
    procedure Manual_Tags_BindUnbind()
    var
        Observer: Codeunit "Probe Observer";
        MA: Codeunit "OB MA Man";
        MB: Codeunit "OB MB Man";
        MC: Codeunit "OB MC Man";
        MD: Codeunit "OB MD Man";
    begin
        Tags('before binding', Observer);
        BindSubscription(MA);
        Tags('MA bound', Observer);
        BindSubscription(MB);
        Tags('MA MB bound', Observer);
        BindSubscription(MC);
        BindSubscription(MD);
        Tags('MA MB MC MD bound', Observer);
        UnbindSubscription(MB);
        Tags('MB unbound', Observer);
        UnbindSubscription(MA);
        UnbindSubscription(MC);
        UnbindSubscription(MD);
        Tags('all unbound', Observer);
        Observer.Expect('before binding T', 'corpus=OBZ1;OBP1;OBZ2;OBE1;OBZ3;OBP2;OBZ4; known=bafxy platform first');
        Observer.Expect('before binding D', 'corpus=OBZ1;OBZ4; known=an platform first');
        Observer.Expect('MA bound T', 'corpus=OBZ1;OBP1;OBMA;OBZ2;OBE1;OBZ3;OBP2;OBZ4; known=bafxy platform first');
        Observer.Expect('MA bound D', 'corpus=OBZ1;OBMA;OBZ4; known=an platform first');
        Observer.Expect('MA MB bound T', 'corpus=OBZ1;OBP1;OBMA;OBZ2;OBE1;OBMB;OBZ3;OBP2;OBZ4; known=bafxy platform first');
        Observer.Expect('MA MB bound D', 'corpus=OBZ1;OBMA;OBMB;OBZ4; known=an platform first');
        Observer.Expect('MA MB MC MD bound T', 'corpus=OBZ1;OBP1;OBMA;OBZ2;OBE1;OBMB;OBZ3;OBMC;OBP2;OBZ4;OBMD; known=bafxy platform first');
        Observer.Expect('MA MB MC MD bound D', 'corpus=OBZ1;OBMA;OBMB;OBMC;OBZ4;OBMD; known=an platform first');
        Observer.Expect('MB unbound T', 'corpus=OBZ1;OBP1;OBMA;OBZ2;OBE1;OBZ3;OBMC;OBP2;OBZ4;OBMD; known=bafxy platform first');
        Observer.Expect('MB unbound D', 'corpus=OBZ1;OBMA;OBMC;OBZ4;OBMD; known=an platform first');
        Observer.Expect('all unbound T', 'corpus=OBZ1;OBP1;OBZ2;OBE1;OBZ3;OBP2;OBZ4; known=bafxy platform first');
        Observer.Expect('all unbound D', 'corpus=OBZ1;OBZ4; known=an platform first');
        Observer.Verify();
    end;

    [Test]
    procedure Manual_Tags_BindOrderReversed()
    var
        Observer: Codeunit "Probe Observer";
        MA: Codeunit "OB MA Man";
        MB: Codeunit "OB MB Man";
        MC: Codeunit "OB MC Man";
        MD: Codeunit "OB MD Man";
    begin
        BindSubscription(MD);
        BindSubscription(MC);
        BindSubscription(MB);
        BindSubscription(MA);
        Tags('bound MD MC MB MA', Observer);
        UnbindSubscription(MA);
        UnbindSubscription(MB);
        UnbindSubscription(MC);
        UnbindSubscription(MD);
        Observer.Expect('bound MD MC MB MA T', 'corpus=OBZ1;OBP1;OBMA;OBZ2;OBE1;OBMB;OBZ3;OBMC;OBP2;OBZ4;OBMD; known=bafxy platform first');
        Observer.Expect('bound MD MC MB MA D', 'corpus=OBZ1;OBMA;OBMB;OBMC;OBZ4;OBMD; known=an platform first');
        Observer.Verify();
    end;

    [Test]
    procedure Manual_Sign_BindUnbind()
    var
        Observer: Codeunit "Probe Observer";
        MA: Codeunit "OB MA Man";
        MB: Codeunit "OB MB Man";
        MC: Codeunit "OB MC Man";
        MD: Codeunit "OB MD Man";
    begin
        Observer.Observe('before binding', RaiseSign(Database::"Posted Assembly Line"));
        BindSubscription(MA);
        Observer.Observe('MA bound', RaiseSign(Database::"Posted Assembly Line"));
        BindSubscription(MB);
        Observer.Observe('MA MB bound', RaiseSign(Database::"Posted Assembly Line"));
        BindSubscription(MC);
        BindSubscription(MD);
        Observer.Observe('MA MB MC MD bound', RaiseSign(Database::"Posted Assembly Line"));
        Observer.Observe('MA MB MC MD bound, warehouse employee', RaiseSign(Database::"Warehouse Employee"));
        UnbindSubscription(MA);
        UnbindSubscription(MB);
        UnbindSubscription(MC);
        UnbindSubscription(MD);
        Observer.Observe('all unbound', RaiseSign(Database::"Posted Assembly Line"));
        Observer.Expect('before binding', '-8766');
        Observer.Expect('MA bound', '-87466');
        Observer.Expect('MA MB bound', '-874654');
        Observer.Expect('MA MB MC MD bound', '-87465322');
        Observer.Expect('MA MB MC MD bound, warehouse employee', '12534678');
        Observer.Expect('all unbound', '-8766');
        Observer.Verify();
    end;

    [Test]
    procedure Manual_Upgrade_PlatformManualAndCorpusManual()
    var
        Observer: Codeunit "Probe Observer";
        BaseManual: Codeunit "Data Upgrade In Progress";
        MA: Codeunit "OB MA Man";
        MD: Codeunit "OB MD Man";
    begin
        Observer.Observe('before binding, Z1 saw', RaiseUpgrade());
        BindSubscription(BaseManual);
        Observer.Observe('Base Application bound, Z1 saw', RaiseUpgrade());
        MA.ClearSeen();
        MD.ClearSeen();
        BindSubscription(MA);
        BindSubscription(MD);
        Observer.Observe('Base Application, MA, MD bound, Z1 saw', RaiseUpgrade());
        Observer.Observe('MA saw with Base Application', MA.Seen());
        Observer.Observe('MD saw with Base Application', MD.Seen());
        UnbindSubscription(BaseManual);
        MA.ClearSeen();
        MD.ClearSeen();
        Observer.Observe('MA, MD bound, Z1 saw', RaiseUpgrade());
        Observer.Observe('MA saw without Base Application', MA.Seen());
        Observer.Observe('MD saw without Base Application', MD.Seen());
        UnbindSubscription(MA);
        UnbindSubscription(MD);
        Observer.Observe('all unbound, Z1 saw', RaiseUpgrade());
        Observer.Expect('before binding, Z1 saw', 'F');
        Observer.Expect('Base Application bound, Z1 saw', 'T');
        Observer.Expect('Base Application, MA, MD bound, Z1 saw', 'T');
        Observer.Expect('MA saw with Base Application', 'T');
        Observer.Expect('MD saw with Base Application', 'T');
        Observer.Expect('MA, MD bound, Z1 saw', 'F');
        Observer.Expect('MA saw without Base Application', 'F');
        Observer.Expect('MD saw without Base Application', 'F');
        Observer.Expect('all unbound, Z1 saw', 'F');
        Observer.Verify();
    end;

    [Test]
    procedure Automatic_Settings_CorpusOnly()
    var
        Observer: Codeunit "Probe Observer";
    begin
        Observer.Observe('settings page id', RaiseSettings());
        Observer.Expect('settings page id', '1234');
        Observer.Verify();
    end;

    [Test]
    procedure Manual_Settings_BindUnbind()
    var
        Observer: Codeunit "Probe Observer";
        MA: Codeunit "OB MA Man";
        MB: Codeunit "OB MB Man";
        MC: Codeunit "OB MC Man";
        MD: Codeunit "OB MD Man";
    begin
        Observer.Observe('before binding', RaiseSettings());
        BindSubscription(MD);
        BindSubscription(MA);
        Observer.Observe('MD MA bound', RaiseSettings());
        BindSubscription(MC);
        BindSubscription(MB);
        Observer.Observe('MD MA MC MB bound', RaiseSettings());
        UnbindSubscription(MA);
        UnbindSubscription(MB);
        UnbindSubscription(MC);
        UnbindSubscription(MD);
        Observer.Observe('all unbound', RaiseSettings());
        Observer.Expect('before binding', '1234');
        Observer.Expect('MD MA bound', '125348');
        Observer.Expect('MD MA MC MB bound', '12534678');
        Observer.Expect('all unbound', '1234');
        Observer.Verify();
    end;
}
