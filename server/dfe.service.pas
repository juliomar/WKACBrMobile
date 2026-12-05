unit dfe.service;

interface

uses
  Data.DB,
  FireDAC.Comp.Client;

type
  TDFService = class
  private
    FDConexao: TFDConnection;
  public
    constructor Create;
    destructor Destroy; override;

    function GetClientes: TDataSet;
    function GetClienteById(const AId: Integer): TDataSet;
    function GetProdutos: TDataSet;
    function GetProdutoWhere(const AWhere: string): TDataSet;
    function GetProdutosPaginado(const AAtual, AQuantidade: Integer): TFDQuery;
    function GetProdutoById(const AId: Integer): TDataSet;
  end;

implementation

uses
  UPoolConnection;

{ TDFService }

constructor TDFService.Create;
begin
  inherited Create;
  FDConexao := TFDConnection.Create(nil);
  FDConexao.ConnectionDefName := NOME_CONEXAO_FB;
end;

destructor TDFService.Destroy;
begin
  FDConexao.Free;
  inherited;
end;

function TDFService.GetClientes: TDataSet;
begin
  FDConexao.ExecSQL('select * from clientes', Result);
end;

function TDFService.GetClienteById(const AId: Integer): TDataSet;
begin
  // consulta parametrizada para evitar SQL Injection
  Result := TFDQuery.Create(nil);
  try
    Result.Connection := FDConexao;
    TFDQuery(Result).Open('select * from clientes where id = :id', [AId]);
  except
    Result.Free;
    raise;
  end;
end;

function TDFService.GetProdutoById(const AId: Integer): TDataSet;
begin
  // consulta parametrizada para evitar SQL Injection
  Result := TFDQuery.Create(nil);
  try
    Result.Connection := FDConexao;
    TFDQuery(Result).Open('select * from produtos where id = :id', [AId]);
  except
    Result.Free;
    raise;
  end;
end;

function TDFService.GetProdutos: TDataSet;
begin
  FDConexao.ExecSQL('select * from produtos', Result);
end;

function TDFService.GetProdutoWhere(const AWhere: string): TDataSet;
begin
  // consulta parametrizada para evitar SQL Injection
  Result := TFDQuery.Create(nil);
  try
    Result.Connection := FDConexao;
    TFDQuery(Result).Open(
      'select * from produtos where descricao like :descricao',
      ['%' + AWhere + '%']
    );
  except
    Result.Free;
    raise;
  end;
end;

function TDFService.GetProdutosPaginado(const AAtual, AQuantidade: Integer): TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  try
    Result.Connection            := FDConexao;
    Result.FetchOptions.RecsSkip := AAtual;
    Result.FetchOptions.RecsMax  := AQuantidade;
    Result.Open('select * from produtos');
  except
    Result.Free;
    raise;
  end;
end;

end.
