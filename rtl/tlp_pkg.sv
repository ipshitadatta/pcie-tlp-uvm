package tlp_pkg;

  // ─── TLP Types (fmt[2:0] + type[4:0] combined) ───
  typedef enum logic [2:0] {
    MWR  = 3'b000,   // Memory Write
    MRD  = 3'b001,   // Memory Read
    CPLD = 3'b010    // Completion with Data
  } tlp_type_e;

  // ─── Completion Status ───
  typedef enum logic [2:0] {
    SC  = 3'b000,   // Successful Completion
    UR  = 3'b001,   // Unsupported Request
    CRS = 3'b010,   // Config Request Retry
    CA  = 3'b100    // Completer Abort
  } cpl_status_e;

  // ─── Credit Pool Types ───
  typedef enum logic [1:0] {
    POSTED     = 2'b00,
    NON_POSTED = 2'b01,
    COMPLETION = 2'b10
  } credit_type_e;

  // ─── TLP Struct (parsed header fields) ───
  typedef struct packed {
    tlp_type_e   tlp_type;
    logic [9:0]  length;        // payload in DWORDs (1 DWORD = 4 bytes)
    logic [15:0] requester_id;  // bus:device:function
    logic [7:0]  tag;           // unique ID for MRd/CplD matching
    logic [63:0] address;       // target memory address
    logic [2:0]  cpl_status;    // completion status (CplD only)
    logic [11:0] byte_count;    // bytes requested (CplD only)
  } tlp_header_t;

  // ─── Parameters ───
  parameter int TLP_DATA_WIDTH  = 128;   // 128-bit TLP bus (4 DWORDs)
  parameter int MAX_TAGS        = 256;   // PCIe Gen3 extended tag space
  parameter int MAX_PAYLOAD     = 32;    // max 32 DWORDs per TLP (128 bytes)
  parameter int REG_FILE_DEPTH  = 16;    // 16 x 32-bit config space regs
  parameter int CREDIT_INIT_P   = 8;     // initial Posted credits
  parameter int CREDIT_INIT_NP  = 8;     // initial Non-Posted credits
  parameter int CREDIT_INIT_CPL = 16;    // initial Completion credits

  // ─── Config Space Register Offsets ───
  parameter logic [7:0] REG_VENDOR_ID   = 8'h00;
  parameter logic [7:0] REG_DEVICE_ID   = 8'h02;
  parameter logic [7:0] REG_COMMAND     = 8'h04;  // RW
  parameter logic [7:0] REG_STATUS      = 8'h06;  // RW1C
  parameter logic [7:0] REG_CLASS_CODE  = 8'h09;  // RO
  parameter logic [7:0] REG_BAR0        = 8'h10;  // RW
  parameter logic [7:0] REG_BAR1        = 8'h14;  // RW
  parameter logic [7:0] REG_CAP_PTR     = 8'h34;  // RO

endpackage
