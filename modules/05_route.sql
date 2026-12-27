USE seatwise;

CREATE TABLE Route (
  Route_ID    INT           NOT NULL AUTO_INCREMENT,
  Source      VARCHAR(50)   NOT NULL,
  Destination VARCHAR(50)   NOT NULL,
  Distance_KM DECIMAL(6,1)  NOT NULL,
  PRIMARY KEY (Route_ID),
  CONSTRAINT uq_route_pair UNIQUE (Source, Destination),
  CONSTRAINT chk_route_distance CHECK (Distance_KM > 0),
  CONSTRAINT chk_route_diff CHECK (Source <> Destination)
);
