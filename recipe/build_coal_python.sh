#!/bin/sh

rm -rf build
mkdir build

cd build

export BUILD_NUMPY_INCLUDE_DIRS=$( $PYTHON -c "import numpy; print (numpy.get_include())")
export TARGET_NUMPY_INCLUDE_DIRS=$SP_DIR/numpy/core/include

echo $BUILD_NUMPY_INCLUDE_DIRS
echo $TARGET_NUMPY_INCLUDE_DIRS

export GENERATE_PYTHON_STUBS=1
if [[ $CONDA_BUILD_CROSS_COMPILATION == 1 ]]; then
  echo "Copying files from $BUILD_NUMPY_INCLUDE_DIRS to $TARGET_NUMPY_INCLUDE_DIRS"
  mkdir -p $TARGET_NUMPY_INCLUDE_DIRS
  cp -r $BUILD_NUMPY_INCLUDE_DIRS/numpy $TARGET_NUMPY_INCLUDE_DIRS
  export GENERATE_PYTHON_STUBS=0
  export Python3_NumPy_INCLUDE_DIR=$TARGET_NUMPY_INCLUDE_DIRS
else
  export Python3_NumPy_INCLUDE_DIR=$BUILD_NUMPY_INCLUDE_DIRS
fi

# coal looks for Python3 but eigenpy >=4 looks for Python, which is not
# found when cross-compiling without this hint
export Python_INCLUDE_DIR=$( $PYTHON -c "import sysconfig; print(sysconfig.get_path('include'))")

# CMAKE_CXX_STANDARD hard coding should be removed in JRLv2
cmake ${CMAKE_ARGS} .. \
      -GNinja \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_CXX_STANDARD=17 \
      -DPYTHON_EXECUTABLE=$PYTHON \
      -DPython_INCLUDE_DIR=$Python_INCLUDE_DIR \
      -DPython3_NumPy_INCLUDE_DIR=$Python3_NumPy_INCLUDE_DIR \
      -DGENERATE_PYTHON_STUBS=$GENERATE_PYTHON_STUBS \
      -DBUILD_PYTHON_INTERFACE=ON \
      -DBUILD_STANDALONE_PYTHON_INTERFACE=ON \
      -DBUILD_TESTING=OFF

ninja
ninja install
