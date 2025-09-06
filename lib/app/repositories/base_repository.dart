abstract class BaseRepository<T> {
  Future<int> create(T entity);
  Future<T?> getById(int id);
  Future<List<T>> getAll();
  Future<bool> update(T entity);
  Future<bool> delete(int id);
  Future<List<T>> search(String query);
}
