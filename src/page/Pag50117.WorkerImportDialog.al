page 50117 "Worker Input Dialog"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    UsageCategory = Administration;
    Caption = 'Input Dialog';
    InstructionalText = 'Please enter the required information:';

    layout
    {
        area(Content)
        {
            group(InputGroup)
            {
                Caption = 'Enter Value';
                field(InputText; InputValue)
                {
                    ApplicationArea = All;
                    Caption = 'Value';
                    ToolTip = 'Enter the value';
                    ShowMandatory = true;
                    Visible = false;
                }
                usercontrol(MyTextBox; "TextboxControl")
                {
                    ApplicationArea = All;
                    Visible = not IstakeoverShift;
                    trigger OnFocusOut(Value: Text)
                    begin
                        SetText(Value);
                        StartWorkerShift(Value);


                    end;
                }
                usercontrol(MyTextBox1; "TextboxControl")
                {
                    ApplicationArea = All;
                    Visible = IstakeoverShift;
                    trigger OnFocusOut(Value: Text)
                    begin
                        SetText(Value);
                        TakeoverWorkerShift(Value);


                    end;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(OK)
            {
                ApplicationArea = All;
                Caption = 'OK';
                Image = Approve;
                ToolTip = 'Confirm the input';
                InFooterBar = true;

                trigger OnAction()
                begin
                    if InputValue = '' then
                        Error('Please enter a value.');
                    CurrPage.Close();
                end;
            }
            action(Cancel)
            {
                ApplicationArea = All;
                Caption = 'Cancel';
                Image = Cancel;
                ToolTip = 'Cancel the input';
                InFooterBar = true;

                trigger OnAction()
                begin
                    InputValue := '';
                    CurrPage.Close();
                end;
            }
        }
    }

    var
        InputValue: Text;
        DialogTitle: Text;
        DialogDescription: Text;
        ShopTimeSheet: Record "Shop Time Sheet";
        TimeEntryNo: Integer;

    procedure SetTitle(NewTitle: Text)
    begin
        DialogTitle := NewTitle;
    end;

    procedure SetDescription(NewDescription: Text)
    begin
        DialogDescription := NewDescription;
    end;

    procedure SetText(DefaultText: Text)
    begin
        InputValue := DefaultText;
    end;

    procedure GetText(): Text
    begin
        exit(InputValue);
    end;

    procedure GetSerial(Value: Integer)
    begin
        TimeEntryNo := Value;
    end;

    trigger OnOpenPage()
    begin
        if DialogTitle <> '' then
            CurrPage.Caption := DialogTitle;
    end;

    procedure StartWorkerShift(No: code[20])
    var
        ShopEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee: Record "Shop Floor Employee";
        AssemblyWorkers: Record "Assembly Workers Lines";
    begin

        ShopEmployee.SetRange("No.", No);
        if ShopEmployee.FindFirst() then begin
            CheckIfClickedIn(ShopEmployee);
            AssemblyWorkers.Init();
            AssemblyWorkers."Employee No." := ShopEmployee."No.";
            AssemblyWorkers."Work Center" := ShopEmployee."Work Center No.";
            AssemblyWorkers."Line No." := GetNextTimeLineNo(ShopEmployee);
            AssemblyWorkers."Start Time" := CurrentDateTime;
            AssemblyWorkers.Insert(true);

            ShopEmployee."Is Active" := true;
            ShopEmployee."Shift Status" := ShopEmployee."Shift Status"::Active;
            ShopEmployee.Modify();
            if ShopFloorEmployee.GetByUser(UserId()) then begin
                ShopFloorEmployee."Active Employee user" := ShopEmployee."No.";
                ShopFloorEmployee.Modify();
            end;

            CurrPage.Close();
        end
    end;

    procedure TakeoverWorkerShift(No: code[20])
    var
        ShopEmployee: Record "Shop Floor Employee";
        ShopFloorEmployee: Record "Shop Floor Employee";
        AssemblyWorkers: Record "Assembly Workers Lines";
    begin
        ShopEmployee.SetRange("No.", No);
        if ShopEmployee.FindFirst() then begin
            if ShopFloorEmployee.GetByUser(UserId()) then begin
                ShopFloorEmployee."Active Employee user" := ShopEmployee."No.";
                ShopFloorEmployee.Modify();
            end;
            CurrPage.Close();

        end
    end;

    procedure istakeover(val: Boolean)
    begin
        IstakeoverShift := val;

    end;

    local procedure GetNextTimeLineNo(ShopEmployee: Record "Shop Floor Employee"): Integer
    var
        TimeSheetLine: Record "Assembly Workers Lines";
    begin
        TimeSheetLine.SetRange("Employee No.", ShopEmployee."No.");
        if TimeSheetLine.FindLast() then
            exit(TimeSheetLine."Line No." + 10000);
        exit(10000);
    end;

    local procedure CheckIfClickedIn(ShopEmployee: Record "Shop Floor Employee")
    var
    begin
        if ShopEmployee."Shift Status" <> ShopEmployee."Shift Status"::"Off Duty" then
            Error('You''re Shift has already Started');

    end;

    var
        IstakeoverShift: Boolean;
        shitchuser: Boolean;
}