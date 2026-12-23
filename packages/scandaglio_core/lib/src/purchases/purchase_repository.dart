import 'package:scandaglio_core/src/purchases/purchase_reader.dart';
import 'package:scandaglio_core/src/purchases/purchase_writer.dart';

/// Full purchase persistence port, implemented by the data layer.
abstract interface class PurchaseRepository
    implements PurchaseReader, PurchaseWriter {}
