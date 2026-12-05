unit UPedidoClass;

interface

uses
  System.Generics.Collections,

  MVCFramework.Serializer.Commons;

type
  [MVCNameCaseAttribute(ncLowerCase)]
  TPedidoItem = class
  private
    FId: Integer;
    FDescricao: string;
    FQuantidade: Integer;
    FValor: Double;
  public
    property Id: Integer read FId write FId;
    property Descricao: string read FDescricao write FDescricao;
    property Quantidade: Integer read FQuantidade write FQuantidade;
    property Valor: Double read FValor write FValor;
  end;

  [MVCNameCaseAttribute(ncLowerCase)]
  TPedido = class
  private
    FNumero: Integer;
    FSerie: Integer;
    FCpf: string;
    FNome: string;
    FItens: TObjectList<TPedidoItem>;
  public
    constructor Create;
    destructor Destroy; override;

    function AsJsonString: string;

    property Numero: Integer read FNumero write FNumero;
    property Serie: Integer read FSerie write FSerie;
    property CPF: string read FCpf write FCpf;
    property Nome: string read FNome write FNome;
    property Itens: TObjectList<TPedidoItem> read FItens write FItens;
  end;

implementation

uses
  MVCFramework.Serializer.JsonDataObjects,
  JsonDataObjects;

{ TPedido }

function TPedido.AsJsonString: string;
var
  LSerializer: TMVCJsonDataObjectsSerializer;
  LJson: TJSONObject;
begin
  LSerializer := TMVCJsonDataObjectsSerializer.Create;
  LJson       := TJSONObject.Create;
  try
    LSerializer.ObjectToJSONObject(Self, LJson, stDefault, []);
    Result := LJson.ToJSON;
  finally
    LSerializer.Free;
    LJson.Free;
  end;
end;

constructor TPedido.Create;
begin
  inherited Create;
  FItens := TObjectList<TPedidoItem>.Create;
end;

destructor TPedido.Destroy;
begin
  FItens.Free;
  inherited;
end;

end.
