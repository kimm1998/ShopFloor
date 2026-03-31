page 50139 "IWX LP Line FactBox"
{
    Caption = 'License Plate Line Details';
    PageType = CardPart;
    SourceTable = "IWX LP Line";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Details)
            {
                Caption = 'License Plate Line Details';
                field("License Plate No."; Rec."License Plate No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the value of the License Plate No. field.', Comment = '%';
                }

                field("Item No."; Rec."No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the item number.';
                    Visible = false;
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    Visible = false;
                    ToolTip = 'Specifies the description of the item.';
                }
                field(Quantity; Rec.Quantity)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the quantity of the item on the license plate.';
                }
                field("Serial No."; Rec."Serial No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the serial number of the item.';
                }

            }
        }
    }
    trigger OnAfterGetCurrRecord()
    var
        myInt: Integer;
    begin
        rec.CalcFields(Active);
        
    end;
}