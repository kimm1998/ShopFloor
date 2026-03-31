page 50109 "Input Dialog2"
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
                    trigger OnValidate()
                    var
                        myInt: Integer;
                    begin
                        CurrPage.Update();
                        if TimeEntryNo <> 0 then begin
                            ShopTimeSheet.SetRange("Entry No.", TimeEntryNo);
                            if ShopTimeSheet.FindFirst() then begin
                                ShopTimeSheet."Serial No." := InputValue;
                                ShopTimeSheet.Modify();
                                ShopTimeSheet.Validate("Serial No.");
                                CurrPage.Close();
                            end;
                        end;
                        InputValue := '';
                        CurrPage.SetFieldFocus.SetFocusOnField('InputText');
                        CurrPage.Update(true);

                    end;
                }
                usercontrol(SetFieldFocus; SetFieldFocus)
                {
                    ApplicationArea = All;
                    trigger Ready()
                    begin
                        CurrPage.SetFieldFocus.SetFocusOnField('InputText');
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
}