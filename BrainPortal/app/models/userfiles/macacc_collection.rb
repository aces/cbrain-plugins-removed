
#
# CBRAIN Project
#
# Copyright (C) 2008-2012
# The Royal Institution for the Advancement of Learning
# McGill University
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.  
#

# Model to represent a Macacc dataset.
class MacaccCollection < FileCollection

  Revision_info=CbrainFileRevision[__FILE__] #:nodoc:

  reset_viewers 
  has_viewer    :macacc_collection

  has_content   :model_file
  has_content   :method  => :get_vertex, :type => :gzip
                               
  private

  #Build the path to the Macacc file associated with the vertex selected and 
  #parameters provided by interface
  def build_path(modality,sk,stat,vertex) 
    stat=get_stat_path(stat)
    modality=get_modality_path(modality)
    #if the stat is invalid return false to show an error
    if stat and modality
      "#{modality}/ICBM152_#{sk}/#{stat}#{vertex}.txt.gz"
    else
      {:file => "public/404.html", :status => "404"}
    end
  end
  
  #Generate the modality folder name  in path
  def get_modality_path(modality)
    if modality == "CT"
      "ICBM152_#{modality}_MACACC_mean"
    else
      "ICBM152_#{modality}_MACACC_size"
    end
  end

  #Generate the statistic folder name in path
  def get_stat_path(stat)
    if stat == "P1"
      "RTF_C_map/RTF_C_"
    elsif stat == "P2"
      "RTF_V_map/RTF_"
    elsif stat == "T"
      "T_map/T_"
    else
      false
    end

  end

  def get_model #:nodoc:
    #pending implementatino
  end

  #
  # Exceptions to prevent large data transfers (content supposed to be streamed only)
  #

  def sync_to_cache(*args)
    raise "Operation not supported"
  end

  def sync_to_provider(*args)
    raise "Operation not supported"
  end

  def cache_prepare(*args)
    raise "Operation not supported"
  end

  def cache_readhandle(*args)
    raise "Operation not supported"
  end

  def cache_writehandle(*args)
    raise "Operation not supported"
  end

  def cache_erase(*args)
    raise "Operation not supported"
  end


  ###############################
  #
  # Content loaders
  #
  ###############################

  def model_file #:nodoc:
    "public/models/surf_reg_model_both.obj" 
  end

  def vertex_file(modality, sk, statistic, vertex) #:nodoc:
    path = build_path(modality, sk, statistic, vertex)
    if path #make sure the path returned is valid
      data = ""
      self.provider_readhandle(path) do |f|
        data = f.read
      end
      data
    end
  end
end
