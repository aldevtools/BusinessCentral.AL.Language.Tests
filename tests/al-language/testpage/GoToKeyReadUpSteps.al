// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testpage/testpage-gotokey-method
// Scope: in-scope
// Fixtures used: table 75572, log codeunit 75573 and list page 75574 of GoToKeyReadUpMatrix.al; Probe Observer 69160 (support app)
// Probe: written against local BC 27.5, 28.5 and 29.0 service tiers; every literal asserted below is what those tiers produced (all three gave identical values for every test).
// Facts: TestPage moves on the modal list of GoToKeyReadUpMatrix.al (sorted descending in a key other than the primary key; opens on its last row) after a first GoToKey, for
//   30 and 60 rows. A test runs a script of moves (G:<key> = GoToKey, N = Next, P = Previous, F = First, L = Last) and records for every move the result, the read log and the key
//   the TestPage stands on. Rows are D01 (last row of the view) to Dnn (first row).
// BC versions: 27, 28, 29

codeunit 75576 "GTK Steps30 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Script: Text;

    local procedure Seed(Rows: Integer)
    var
        Doc: Record "GTK Doc";
        i: Integer;
    begin
        Doc.DeleteAll();
        for i := 1 to Rows do begin
            Doc."No." := 'D' + Format(i, 2, '<Integer,2><Filler Character,0>');
            Doc."Posting Date" := 20260101D + i;
            Doc.Insert();
        end;
    end;

    local procedure Run(Rows: Integer; NewScript: Text)
    var
        Doc: Record "GTK Doc";
        Log: Codeunit "GTK Doc Log";
    begin
        Seed(Rows);
        Log.Setup('', '', false);
        Script := NewScript;
        Observer.Observe('RunModal', Format(Page.RunModal(Page::"GTK Docs Desc", Doc)));
        Observer.Observe('picked', Doc."No.");
    end;

    [ModalPageHandler]
    procedure StepHandler(var Docs: TestPage "GTK Docs Desc")
    var
        Log: Codeunit "GTK Doc Log";
        Move: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('opening log', Log.Take());
        foreach Move in Script.Split('|') do begin
            i += 1;
            case CopyStr(Move, 1, 1) of
                'G':
                    Moved := Docs.GoToKey(CopyStr(Move, 3));
                'N':
                    Moved := Docs.Next();
                'P':
                    Moved := Docs.Previous();
                'F':
                    Moved := Docs.First();
                'L':
                    Moved := Docs.Last();
            end;
            Observer.Observe(Format(i) + ' ' + Move, Format(Moved));
            Observer.Observe(Format(i) + ' log', Log.Take());
            Observer.Observe(Format(i) + ' current', Docs.No.Value());
        end;
        Docs.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_N()
    begin
        Run(30, 'G:D15|N');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Walk_N_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_N_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_N_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_P()
    begin
        Run(30, 'G:D15|P');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Walk_P_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_P_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_P_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_F()
    begin
        Run(30, 'G:D15|F');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Walk_F_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_F_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_F_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_L()
    begin
        Run(30, 'G:D15|L');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Walk_L_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_L_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_L_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GS()
    begin
        Run(30, 'G:D15|G:D15');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Walk_GS_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GS_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GS_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GM()
    begin
        Run(30, 'G:D15|G:Z999');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Walk_GM_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GM_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GM_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GB()
    begin
        Run(30, 'G:D15|G:D12');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Walk_GB_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GB_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GB_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GB1()
    begin
        Run(30, 'G:D15|G:D14');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Walk_GB1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GB1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GB1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GBL()
    begin
        Run(30, 'G:D15|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Walk_GBL_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GBL_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GBL_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GA()
    begin
        Run(30, 'G:D15|G:D18');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Walk_GA_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GA_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GA_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GA1()
    begin
        Run(30, 'G:D15|G:D16');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Walk_GA1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GA1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GA1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Walk_GAF()
    begin
        Run(30, 'G:D15|G:D30');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Walk_GAF_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GAF_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Walk_GAF_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_N()
    begin
        Run(30, 'G:D15|N|N');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Next_N_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_N_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_N_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_P()
    begin
        Run(30, 'G:D15|N|P');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Next_P_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_P_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_P_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_F()
    begin
        Run(30, 'G:D15|N|F');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Next_F_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_F_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_F_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_L()
    begin
        Run(30, 'G:D15|N|L');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Next_L_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_L_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_L_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GS()
    begin
        Run(30, 'G:D15|N|G:D14');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Next_GS_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GS_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GS_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GM()
    begin
        Run(30, 'G:D15|N|G:Z999');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Next_GM_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GM_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GM_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GB()
    begin
        Run(30, 'G:D15|N|G:D11');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Next_GB_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GB_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GB_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GB1()
    begin
        Run(30, 'G:D15|N|G:D13');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Next_GB1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GB1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GB1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GBL()
    begin
        Run(30, 'G:D15|N|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Next_GBL_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GBL_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GBL_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GA()
    begin
        Run(30, 'G:D15|N|G:D17');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Next_GA_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GA_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GA_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GA1()
    begin
        Run(30, 'G:D15|N|G:D15');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Next_GA1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GA1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GA1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Next_GAF()
    begin
        Run(30, 'G:D15|N|G:D30');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Next_GAF_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GAF_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Next_GAF_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_N()
    begin
        Run(30, 'G:D01|G:D30|N');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromLast_N_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_N_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_N_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_P()
    begin
        Run(30, 'G:D01|G:D30|P');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromLast_P_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_P_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_P_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_F()
    begin
        Run(30, 'G:D01|G:D30|F');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromLast_F_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_F_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_F_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_L()
    begin
        Run(30, 'G:D01|G:D30|L');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromLast_L_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_L_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_L_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_GS()
    begin
        Run(30, 'G:D01|G:D30|G:D30');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromLast_GS_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_GS_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_GS_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_GM()
    begin
        Run(30, 'G:D01|G:D30|G:Z999');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromLast_GM_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_GM_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_GM_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_GB()
    begin
        Run(30, 'G:D01|G:D30|G:D27');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromLast_GB_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_GB_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_GB_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_GB1()
    begin
        Run(30, 'G:D01|G:D30|G:D29');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromLast_GB1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_GB1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_GB1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromLast_GBL()
    begin
        Run(30, 'G:D01|G:D30|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromLast_GBL_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_GBL_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromLast_GBL_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_N()
    begin
        Run(30, 'G:D15|G:D30|N');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromMid_N_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_N_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_N_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_P()
    begin
        Run(30, 'G:D15|G:D30|P');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromMid_P_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_P_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_P_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_F()
    begin
        Run(30, 'G:D15|G:D30|F');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromMid_F_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_F_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_F_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_L()
    begin
        Run(30, 'G:D15|G:D30|L');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromMid_L_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_L_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_L_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_GS()
    begin
        Run(30, 'G:D15|G:D30|G:D30');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromMid_GS_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_GS_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_GS_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_GM()
    begin
        Run(30, 'G:D15|G:D30|G:Z999');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromMid_GM_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_GM_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_GM_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_GB()
    begin
        Run(30, 'G:D15|G:D30|G:D27');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromMid_GB_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_GB_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_GB_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_GB1()
    begin
        Run(30, 'G:D15|G:D30|G:D29');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromMid_GB1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_GB1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_GB1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_UpFromMid_GBL()
    begin
        Run(30, 'G:D15|G:D30|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_UpFromMid_GBL_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_GBL_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_UpFromMid_GBL_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_N()
    begin
        Run(30, 'G:Z999|N');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Missing_N_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_N_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_N_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_P()
    begin
        Run(30, 'G:Z999|P');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Missing_P_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_P_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_P_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_F()
    begin
        Run(30, 'G:Z999|F');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Missing_F_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_F_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_F_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_L()
    begin
        Run(30, 'G:Z999|L');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Missing_L_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_L_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_L_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_GS()
    begin
        Run(30, 'G:Z999|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Missing_GS_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_GS_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_GS_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_GM()
    begin
        Run(30, 'G:Z999|G:Z999');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Missing_GM_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_GM_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_GM_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_GA()
    begin
        Run(30, 'G:Z999|G:D04');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Missing_GA_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_GA_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_GA_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_GA1()
    begin
        Run(30, 'G:Z999|G:D02');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Missing_GA1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_GA1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_GA1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_Missing_GAF()
    begin
        Run(30, 'G:Z999|G:D30');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_Missing_GAF_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_GAF_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_Missing_GAF_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_N()
    begin
        Run(30, 'G:D30|N');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_WalkFirst_N_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_N_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_N_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_P()
    begin
        Run(30, 'G:D30|P');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_WalkFirst_P_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_P_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_P_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_F()
    begin
        Run(30, 'G:D30|F');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_WalkFirst_F_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_F_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_F_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_L()
    begin
        Run(30, 'G:D30|L');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_WalkFirst_L_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_L_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_L_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_GS()
    begin
        Run(30, 'G:D30|G:D30');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_WalkFirst_GS_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_GS_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_GS_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_GM()
    begin
        Run(30, 'G:D30|G:Z999');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_WalkFirst_GM_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_GM_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_GM_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_GB()
    begin
        Run(30, 'G:D30|G:D27');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_WalkFirst_GB_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_GB_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_GB_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_GB1()
    begin
        Run(30, 'G:D30|G:D29');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_WalkFirst_GB1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_GB1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_GB1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps30_WalkFirst_GBL()
    begin
        Run(30, 'G:D30|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Steps30_WalkFirst_GBL_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_GBL_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps30_WalkFirst_GBL_More3()
    begin
        Observer.More();
    end;
}

codeunit 75577 "GTK Steps60 Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Script: Text;

    local procedure Seed(Rows: Integer)
    var
        Doc: Record "GTK Doc";
        i: Integer;
    begin
        Doc.DeleteAll();
        for i := 1 to Rows do begin
            Doc."No." := 'D' + Format(i, 2, '<Integer,2><Filler Character,0>');
            Doc."Posting Date" := 20260101D + i;
            Doc.Insert();
        end;
    end;

    local procedure Run(Rows: Integer; NewScript: Text)
    var
        Doc: Record "GTK Doc";
        Log: Codeunit "GTK Doc Log";
    begin
        Seed(Rows);
        Log.Setup('', '', false);
        Script := NewScript;
        Observer.Observe('RunModal', Format(Page.RunModal(Page::"GTK Docs Desc", Doc)));
        Observer.Observe('picked', Doc."No.");
    end;

    [ModalPageHandler]
    procedure StepHandler(var Docs: TestPage "GTK Docs Desc")
    var
        Log: Codeunit "GTK Doc Log";
        Move: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('opening log', Log.Take());
        foreach Move in Script.Split('|') do begin
            i += 1;
            case CopyStr(Move, 1, 1) of
                'G':
                    Moved := Docs.GoToKey(CopyStr(Move, 3));
                'N':
                    Moved := Docs.Next();
                'P':
                    Moved := Docs.Previous();
                'F':
                    Moved := Docs.First();
                'L':
                    Moved := Docs.Last();
            end;
            Observer.Observe(Format(i) + ' ' + Move, Format(Moved));
            Observer.Observe(Format(i) + ' log', Log.Take());
            Observer.Observe(Format(i) + ' current', Docs.No.Value());
        end;
        Docs.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_N()
    begin
        Run(60, 'G:D30|N');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Walk_N_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_N_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_N_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_P()
    begin
        Run(60, 'G:D30|P');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Walk_P_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_P_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_P_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_F()
    begin
        Run(60, 'G:D30|F');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Walk_F_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_F_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_F_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_L()
    begin
        Run(60, 'G:D30|L');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Walk_L_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_L_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_L_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GS()
    begin
        Run(60, 'G:D30|G:D30');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Walk_GS_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GS_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GS_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GM()
    begin
        Run(60, 'G:D30|G:Z999');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Walk_GM_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GM_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GM_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GB()
    begin
        Run(60, 'G:D30|G:D27');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Walk_GB_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GB_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GB_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GB1()
    begin
        Run(60, 'G:D30|G:D29');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Walk_GB1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GB1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GB1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GBL()
    begin
        Run(60, 'G:D30|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Walk_GBL_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GBL_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GBL_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GA()
    begin
        Run(60, 'G:D30|G:D33');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Walk_GA_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GA_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GA_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GA1()
    begin
        Run(60, 'G:D30|G:D31');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Walk_GA1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GA1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GA1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Walk_GAF()
    begin
        Run(60, 'G:D30|G:D60');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Walk_GAF_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GAF_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Walk_GAF_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_N()
    begin
        Run(60, 'G:D30|N|N');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Next_N_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_N_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_N_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_P()
    begin
        Run(60, 'G:D30|N|P');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Next_P_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_P_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_P_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_F()
    begin
        Run(60, 'G:D30|N|F');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Next_F_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_F_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_F_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_L()
    begin
        Run(60, 'G:D30|N|L');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Next_L_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_L_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_L_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GS()
    begin
        Run(60, 'G:D30|N|G:D29');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Next_GS_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GS_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GS_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GM()
    begin
        Run(60, 'G:D30|N|G:Z999');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Next_GM_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GM_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GM_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GB()
    begin
        Run(60, 'G:D30|N|G:D26');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Next_GB_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GB_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GB_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GB1()
    begin
        Run(60, 'G:D30|N|G:D28');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Next_GB1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GB1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GB1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GBL()
    begin
        Run(60, 'G:D30|N|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Next_GBL_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GBL_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GBL_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GA()
    begin
        Run(60, 'G:D30|N|G:D32');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Next_GA_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GA_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GA_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GA1()
    begin
        Run(60, 'G:D30|N|G:D30');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Next_GA1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GA1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GA1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Next_GAF()
    begin
        Run(60, 'G:D30|N|G:D60');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Next_GAF_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GAF_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Next_GAF_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_N()
    begin
        Run(60, 'G:D01|G:D60|N');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromLast_N_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_N_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_N_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_P()
    begin
        Run(60, 'G:D01|G:D60|P');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromLast_P_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_P_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_P_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_F()
    begin
        Run(60, 'G:D01|G:D60|F');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromLast_F_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_F_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_F_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_L()
    begin
        Run(60, 'G:D01|G:D60|L');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromLast_L_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_L_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_L_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_GS()
    begin
        Run(60, 'G:D01|G:D60|G:D60');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromLast_GS_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_GS_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_GS_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_GM()
    begin
        Run(60, 'G:D01|G:D60|G:Z999');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromLast_GM_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_GM_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_GM_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_GB()
    begin
        Run(60, 'G:D01|G:D60|G:D57');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromLast_GB_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_GB_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_GB_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_GB1()
    begin
        Run(60, 'G:D01|G:D60|G:D59');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromLast_GB1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_GB1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_GB1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromLast_GBL()
    begin
        Run(60, 'G:D01|G:D60|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromLast_GBL_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_GBL_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromLast_GBL_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_N()
    begin
        Run(60, 'G:D30|G:D60|N');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromMid_N_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_N_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_N_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_P()
    begin
        Run(60, 'G:D30|G:D60|P');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromMid_P_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_P_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_P_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_F()
    begin
        Run(60, 'G:D30|G:D60|F');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromMid_F_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_F_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_F_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_L()
    begin
        Run(60, 'G:D30|G:D60|L');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromMid_L_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_L_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_L_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_GS()
    begin
        Run(60, 'G:D30|G:D60|G:D60');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromMid_GS_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_GS_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_GS_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_GM()
    begin
        Run(60, 'G:D30|G:D60|G:Z999');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromMid_GM_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_GM_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_GM_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_GB()
    begin
        Run(60, 'G:D30|G:D60|G:D57');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromMid_GB_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_GB_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_GB_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_GB1()
    begin
        Run(60, 'G:D30|G:D60|G:D59');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromMid_GB1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_GB1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_GB1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_UpFromMid_GBL()
    begin
        Run(60, 'G:D30|G:D60|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_UpFromMid_GBL_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_GBL_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_UpFromMid_GBL_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_N()
    begin
        Run(60, 'G:Z999|N');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Missing_N_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_N_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_N_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_P()
    begin
        Run(60, 'G:Z999|P');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Missing_P_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_P_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_P_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_F()
    begin
        Run(60, 'G:Z999|F');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Missing_F_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_F_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_F_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_L()
    begin
        Run(60, 'G:Z999|L');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Missing_L_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_L_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_L_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_GS()
    begin
        Run(60, 'G:Z999|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Missing_GS_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_GS_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_GS_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_GM()
    begin
        Run(60, 'G:Z999|G:Z999');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Missing_GM_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_GM_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_GM_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_GA()
    begin
        Run(60, 'G:Z999|G:D04');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Missing_GA_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_GA_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_GA_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_GA1()
    begin
        Run(60, 'G:Z999|G:D02');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Missing_GA1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_GA1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_GA1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_Missing_GAF()
    begin
        Run(60, 'G:Z999|G:D60');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_Missing_GAF_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_GAF_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_Missing_GAF_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_N()
    begin
        Run(60, 'G:D60|N');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_WalkFirst_N_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_N_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_N_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_P()
    begin
        Run(60, 'G:D60|P');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_WalkFirst_P_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_P_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_P_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_F()
    begin
        Run(60, 'G:D60|F');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_WalkFirst_F_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_F_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_F_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_L()
    begin
        Run(60, 'G:D60|L');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_WalkFirst_L_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_L_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_L_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_GS()
    begin
        Run(60, 'G:D60|G:D60');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_WalkFirst_GS_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_GS_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_GS_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_GM()
    begin
        Run(60, 'G:D60|G:Z999');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_WalkFirst_GM_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_GM_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_GM_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_GB()
    begin
        Run(60, 'G:D60|G:D57');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_WalkFirst_GB_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_GB_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_GB_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_GB1()
    begin
        Run(60, 'G:D60|G:D59');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_WalkFirst_GB1_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_GB1_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_GB1_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Steps60_WalkFirst_GBL()
    begin
        Run(60, 'G:D60|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Steps60_WalkFirst_GBL_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_GBL_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Steps60_WalkFirst_GBL_More3()
    begin
        Observer.More();
    end;
}

codeunit 75578 "GTK Seq Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        Script: Text;

    local procedure Seed(Rows: Integer)
    var
        Doc: Record "GTK Doc";
        i: Integer;
    begin
        Doc.DeleteAll();
        for i := 1 to Rows do begin
            Doc."No." := 'D' + Format(i, 2, '<Integer,2><Filler Character,0>');
            Doc."Posting Date" := 20260101D + i;
            Doc.Insert();
        end;
    end;

    local procedure Run(Rows: Integer; NewScript: Text)
    var
        Doc: Record "GTK Doc";
        Log: Codeunit "GTK Doc Log";
    begin
        Seed(Rows);
        Log.Setup('', '', false);
        Script := NewScript;
        Observer.Observe('RunModal', Format(Page.RunModal(Page::"GTK Docs Desc", Doc)));
        Observer.Observe('picked', Doc."No.");
    end;

    [ModalPageHandler]
    procedure StepHandler(var Docs: TestPage "GTK Docs Desc")
    var
        Log: Codeunit "GTK Doc Log";
        Move: Text;
        Moved: Boolean;
        i: Integer;
    begin
        Observer.Observe('opening log', Log.Take());
        foreach Move in Script.Split('|') do begin
            i += 1;
            case CopyStr(Move, 1, 1) of
                'G':
                    Moved := Docs.GoToKey(CopyStr(Move, 3));
                'N':
                    Moved := Docs.Next();
                'P':
                    Moved := Docs.Previous();
                'F':
                    Moved := Docs.First();
                'L':
                    Moved := Docs.Last();
            end;
            Observer.Observe(Format(i) + ' ' + Move, Format(Moved));
            Observer.Observe(Format(i) + ' log', Log.Take());
            Observer.Observe(Format(i) + ' current', Docs.No.Value());
        end;
        Docs.OK().Invoke();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_01()
    begin
        Run(30, 'G:D15|N|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_01_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_01_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_01_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_02()
    begin
        Run(30, 'G:D15|N|P');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_02_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_02_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_02_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_03()
    begin
        Run(30, 'G:D15|N|G:D10');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_03_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_03_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_03_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_04()
    begin
        Run(30, 'G:D15|N|G:D20');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_04_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_04_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_04_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_05()
    begin
        Run(30, 'G:D15|G:D10|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_05_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_05_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_05_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_06()
    begin
        Run(30, 'G:D15|G:D10|G:D06');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_06_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_06_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_06_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_07()
    begin
        Run(30, 'G:D15|G:D30|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_07_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_07_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_07_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_08()
    begin
        Run(30, 'G:D15|G:D30|G:D15');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_08_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_08_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_08_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_09()
    begin
        Run(30, 'G:Z999|N|G:D15');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_09_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_09_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_09_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_10()
    begin
        Run(30, 'G:Z999|G:D15|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_10_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_10_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_10_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_11()
    begin
        Run(30, 'G:D30|N|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_11_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_11_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_11_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_12()
    begin
        Run(30, 'G:D15|P|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_12_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_12_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_12_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_13()
    begin
        Run(30, 'G:D15|F|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_13_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_13_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_13_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_14()
    begin
        Run(30, 'G:D15|L|P');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_14_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_14_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_14_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_15()
    begin
        Run(30, 'G:D01|G:D30|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_15_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_15_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_15_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_16()
    begin
        Run(30, 'G:D15|N|F');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_16_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_16_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_16_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq30_17()
    begin
        Run(30, 'G:D15|G:D30|P');
        Observer.Finish();
    end;

    [Test]
    procedure Seq30_17_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_17_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq30_17_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_01()
    begin
        Run(60, 'G:D30|N|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_01_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_01_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_01_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_02()
    begin
        Run(60, 'G:D30|N|P');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_02_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_02_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_02_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_03()
    begin
        Run(60, 'G:D30|N|G:D25');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_03_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_03_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_03_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_04()
    begin
        Run(60, 'G:D30|N|G:D35');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_04_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_04_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_04_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_05()
    begin
        Run(60, 'G:D30|G:D25|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_05_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_05_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_05_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_06()
    begin
        Run(60, 'G:D30|G:D25|G:D21');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_06_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_06_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_06_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_07()
    begin
        Run(60, 'G:D30|G:D60|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_07_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_07_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_07_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_08()
    begin
        Run(60, 'G:D30|G:D60|G:D30');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_08_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_08_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_08_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_09()
    begin
        Run(60, 'G:Z999|N|G:D30');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_09_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_09_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_09_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_10()
    begin
        Run(60, 'G:Z999|G:D30|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_10_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_10_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_10_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_11()
    begin
        Run(60, 'G:D60|N|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_11_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_11_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_11_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_12()
    begin
        Run(60, 'G:D30|P|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_12_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_12_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_12_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_13()
    begin
        Run(60, 'G:D30|F|N');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_13_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_13_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_13_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_14()
    begin
        Run(60, 'G:D30|L|P');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_14_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_14_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_14_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_15()
    begin
        Run(60, 'G:D01|G:D60|G:D01');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_15_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_15_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_15_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_16()
    begin
        Run(60, 'G:D30|N|F');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_16_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_16_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_16_More3()
    begin
        Observer.More();
    end;

    [Test]
    [HandlerFunctions('StepHandler')]
    procedure Seq60_17()
    begin
        Run(60, 'G:D30|G:D60|P');
        Observer.Finish();
    end;

    [Test]
    procedure Seq60_17_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_17_More2()
    begin
        Observer.More();
    end;

    [Test]
    procedure Seq60_17_More3()
    begin
        Observer.More();
    end;
}
